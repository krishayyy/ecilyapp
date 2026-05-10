//
//  ClassroomService.swift
//  ecily

import Foundation
import Combine
import FirebaseFirestore
import FirebaseAuth

struct Classroom: Codable, Identifiable {
    @DocumentID var id: String?
    var code: String           // 6-char uppercase alphanumeric, e.g. "XK9P2Q"
    var teacherUID: String
    var teacherName: String
    var teacherEmail: String
    var studentUIDs: [String]
    var createdAt: Date
    var courseName: String     // e.g. "Period 3 Personal Finance"
    var schoolName: String?

    var studentCount: Int { studentUIDs.count }
}

@MainActor
class ClassroomService: ObservableObject {
    @Published var classroom: Classroom? = nil       // currently selected classroom
    @Published var classrooms: [Classroom] = []      // all classrooms owned by current teacher
    @Published var students: [EcilyUser] = []
    @Published var isLoading = false
    @Published var errorMessage: String? = nil

    private let db = Firestore.firestore()

    // MARK: - Teacher: Create classroom
    func createClassroom(teacherUID: String, teacherName: String, teacherEmail: String, courseName: String, schoolName: String?) async throws -> String {
        let code = generateCode()
        let classroom = Classroom(
            code: code,
            teacherUID: teacherUID,
            teacherName: teacherName,
            teacherEmail: teacherEmail,
            studentUIDs: [],
            createdAt: Date(),
            courseName: courseName,
            schoolName: schoolName
        )
        try db.collection("classrooms").document(code).setData(from: classroom)
        self.classroom = classroom
        if !classrooms.contains(where: { $0.code == code }) {
            classrooms.append(classroom)
        }
        return code
    }

    /// Switch the active classroom (e.g. teacher with multiple periods).
    func switchActiveClassroom(to code: String) async {
        guard let room = classrooms.first(where: { $0.code == code }) else { return }
        classroom = room
        await loadStudents(uids: room.studentUIDs)
    }

    /// Delete a classroom permanently (teacher-initiated). Removes the document and clears students from it.
    func deleteClassroom(code: String) async throws {
        let ref = db.collection("classrooms").document(code)
        try await ref.delete()
        classrooms.removeAll { $0.code == code }
        if classroom?.code == code {
            classroom = classrooms.first
            if let next = classroom {
                await loadStudents(uids: next.studentUIDs)
            } else {
                students = []
            }
        }
    }

    // MARK: - Teacher: Load classroom + all students
    func loadTeacherClassroom(teacherUID: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let snap = try await db.collection("classrooms")
                .whereField("teacherUID", isEqualTo: teacherUID)
                .getDocuments()

            let rooms = snap.documents.compactMap { try? $0.data(as: Classroom.self) }
                .sorted { $0.createdAt < $1.createdAt }
            classrooms = rooms
            classroom = rooms.first
            if let active = classroom {
                await loadStudents(uids: active.studentUIDs)
            } else {
                students = []
            }
        } catch {
            errorMessage = "Couldn't load classroom: \(error.localizedDescription)"
        }
    }

    // MARK: - Student: Join classroom by code
    func joinClassroom(code: String, studentUID: String) async throws {
        let upper = code.uppercased()
        let ref = db.collection("classrooms").document(upper)
        let doc = try await ref.getDocument()
        guard doc.exists else {
            throw ClassroomError.invalidCode
        }
        try await ref.updateData([
            "studentUIDs": FieldValue.arrayUnion([studentUID])
        ])
        classroom = try doc.data(as: Classroom.self)
    }

    // MARK: - Student: Leave classroom
    func leaveClassroom(code: String, studentUID: String) async throws {
        let ref = db.collection("classrooms").document(code.uppercased())
        try await ref.updateData([
            "studentUIDs": FieldValue.arrayRemove([studentUID])
        ])
        classroom = nil
        students = []
    }

    // MARK: - Teacher: Remove a student
    func removeStudent(uid: String) async throws {
        guard let code = classroom?.code else { return }
        let ref = db.collection("classrooms").document(code)
        try await ref.updateData([
            "studentUIDs": FieldValue.arrayRemove([uid])
        ])
        students.removeAll { $0.uid == uid }
        classroom?.studentUIDs.removeAll { $0 == uid }
    }

    // MARK: - Load student profiles
    private func loadStudents(uids: [String]) async {
        guard !uids.isEmpty else { students = []; return }
        do {
            // Firestore `in` queries max out at 30 — chunk if needed
            var loaded: [EcilyUser] = []
            for chunk in uids.chunked(into: 30) {
                let snap = try await db.collection("users")
                    .whereField("uid", in: chunk)
                    .getDocuments()
                let batch = snap.documents.compactMap { try? $0.data(as: EcilyUser.self) }
                loaded.append(contentsOf: batch)
            }
            students = loaded.sorted { $0.name < $1.name }
        } catch {
            errorMessage = "Couldn't load students: \(error.localizedDescription)"
        }
    }

    // MARK: - Code generation
    private func generateCode() -> String {
        let chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789" // no ambiguous 0/O 1/I
        return String((0..<6).map { _ in chars.randomElement()! })
    }

    // MARK: - Analytics (teacher dashboard)

    /// Students who were active in the last 7 days.
    func activeThisWeek() -> Int {
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return students.filter { ($0.lastActiveDate ?? .distantPast) >= cutoff }.count
    }

    /// Average JumpStart completion % across all students (0–100).
    func avgJumpStartCompletion() -> Int {
        guard !students.isEmpty else { return 0 }
        let total = students.reduce(0.0) { $0 + jumpStartCompletionFor(student: $1) }
        return Int(total / Double(students.count))
    }

    /// How many of the 32 standards have ≥50% class completion.
    func standardsMet() -> Int {
        let allStandards = JumpStartStandards.allStandards
        return allStandards.filter { standard in
            guard !students.isEmpty else { return false }
            let completedCount = students.filter { student in
                student.completedLessons.contains(where: { standard.coveringLessonIDs.contains($0) })
            }.count
            return Double(completedCount) / Double(students.count) >= 0.5
        }.count
    }

    /// Average completion fraction (0–1) for a given JumpStart topic across all students.
    func topicAverage(for topic: JSTopicArea) -> Double {
        let relevant = JumpStartStandards.allStandards.filter { $0.topicArea == topic }
        guard !relevant.isEmpty, !students.isEmpty else { return 0 }
        let total = students.reduce(0.0) { sum, student in
            let done = relevant.filter { std in
                student.completedLessons.contains(where: { std.coveringLessonIDs.contains($0) })
            }.count
            return sum + Double(done) / Double(relevant.count)
        }
        return total / Double(students.count)
    }

    /// JumpStart completion percentage (0–100) for a single student.
    func jumpStartCompletionFor(student: EcilyUser) -> Double {
        let all = JumpStartStandards.allStandards
        guard !all.isEmpty else { return 0 }
        let completed = all.filter { std in
            student.completedLessons.contains(where: { std.coveringLessonIDs.contains($0) })
        }.count
        return Double(completed) / Double(all.count) * 100
    }
}

// MARK: - Errors
enum ClassroomError: LocalizedError {
    case invalidCode
    case alreadyInClass

    var errorDescription: String? {
        switch self {
        case .invalidCode:    return "That code doesn't match any classroom. Check with your teacher."
        case .alreadyInClass: return "You're already in a class."
        }
    }
}

// MARK: - Array chunk helper
private extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map { Array(self[$0..<Swift.min($0 + size, count)]) }
    }
}
