import Foundation
import Combine
import SwiftUI
import FirebaseFirestore
import FirebaseAuth

@MainActor
class UserViewModel: ObservableObject {
    @Published var user: EcilyUser?
    @Published var isProfileComplete = false
    @Published var isLoadingUser = true
    @Published var colorScheme: ColorScheme? = .dark
    @Published var saveError: String?

    private let db = Firestore.firestore()

    func loadUser(uid: String) async {
        isLoadingUser = true
        do {
            let doc = try await db.collection("users").document(uid).getDocument()
            if let loaded = try? doc.data(as: EcilyUser.self) {
                self.user = loaded
                self.isProfileComplete = loaded.isOnboardingComplete
                self.colorScheme = loaded.colorScheme == .dark ? .dark : .light
            }
        } catch {
            print("Error loading user: \(error)")
        }
        isLoadingUser = false
    }

    func saveUser(_ user: EcilyUser) async {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        do {
            try db.collection("users").document(uid).setData(from: user)
            self.user = user
            self.isProfileComplete = user.isOnboardingComplete
        } catch {
            AppConstants.logError(error, context: "saveUser")
            self.saveError = "Failed to save progress. Check your connection."
        }
    }

    func createNewUser(uid: String, name: String, email: String) async {
        let newUser = EcilyUser.newUser(uid: uid, name: name, email: email)
        await saveUser(newUser)
    }

    func updateOnboarding(age: Int, state: USState, situation: MoneySituation, goals: [FinancialGoal], style: ExplanationStyle, scheme: AppColorScheme, birthday: Date? = nil, role: UserRole = .independent, classroomCode: String? = nil) async {
        guard var updated = user else { return }
        updated.age = age
        updated.state = state
        updated.moneySituation = situation
        updated.goals = goals
        updated.explanationStyle = style
        updated.colorScheme = scheme
        if let b = birthday { updated.birthday = b }
        updated.role = role
        updated.classroomCode = role == .student ? classroomCode : nil
        updated.isOnboardingComplete = true
        await saveUser(updated)

        // If joining a classroom as student, register with Firebase
        if role == .student, let code = classroomCode, !code.isEmpty {
            let service = ClassroomService()
            try? await service.joinClassroom(code: code, studentUID: updated.uid)
        }
    }

    func createTeacherClassroom(courseName: String, schoolName: String?) async {
        guard var updated = user else { return }
        let service = ClassroomService()
        do {
            let code = try await service.createClassroom(
                teacherUID: updated.uid,
                teacherName: updated.name,
                teacherEmail: updated.email,
                courseName: courseName,
                schoolName: schoolName
            )
            updated.ownClassroomCode = code
            await saveUser(updated)
        } catch {
            saveError = "Failed to create classroom: \(error.localizedDescription)"
        }
    }

    func storePersonalizedPath(worldOrder: [String], message: String) async {
        guard var updated = user else { return }
        updated.recommendedWorldOrder = worldOrder
        updated.personalizedWelcomeMessage = message
        await saveUser(updated)
    }

    func addXP(_ amount: Int) async {
        guard var updated = user else { return }
        updated.xp += amount
        updated.level = calculateLevel(xp: updated.xp)
        await saveUser(updated)
    }

    func addCoins(_ amount: Int) async {
        guard var updated = user else { return }
        updated.ecilyCoins += amount
        await saveUser(updated)
    }

    func setCurrentLesson(lessonID: String?, worldID: String?) async {
        guard var updated = user else { return }
        updated.currentLessonID = lessonID
        updated.currentWorldID = worldID
        await saveUser(updated)
    }

    func markLessonComplete(lessonID: String, worldID: String, xp: Int, coins: Int) async {
        guard var updated = user else { return }
        // Clear live status now that the lesson is finished
        updated.currentLessonID = nil
        updated.currentWorldID = nil
        if !updated.completedLessons.contains(lessonID) {
            updated.completedLessons.append(lessonID)
            updated.xp += xp
            updated.ecilyCoins += coins
            updated.level = calculateLevel(xp: updated.xp)
            if updated.worldProgress[worldID] == nil {
                updated.worldProgress[worldID] = WorldProgress(
                    completedLessons: [],
                    masteryLevel: .beginner,
                    totalXP: 0
                )
            }
            updated.worldProgress[worldID]?.completedLessons.append(lessonID)
            updated.worldProgress[worldID]?.totalXP += xp
        }
        // Streak update (merged to avoid double-save)
        let now = Date()
        if let last = updated.lastActiveDate {
            let daysDiff = Calendar.current.dateComponents([.day], from: last, to: now).day ?? 0
            if daysDiff == 1 {
                updated.streak += 1
                updated.ecilyCoins += AppConstants.coinsPerStreak
            } else if daysDiff > 1 {
                if updated.streakFreezeCount > 0 {
                    updated.streakFreezeCount -= 1
                } else {
                    updated.streak = 1
                }
            }
        } else {
            updated.streak = 1
        }
        updated.lastActiveDate = now
        await saveUser(updated)
        NotificationManager.shared.scheduleStreakReminder(streakCount: updated.streak)
    }

    func updateStreak() async {
        guard var updated = user else { return }
        let now = Date()
        if let last = updated.lastActiveDate {
            let daysDiff = Calendar.current.dateComponents([.day], from: last, to: now).day ?? 0
            if daysDiff == 1 {
                updated.streak += 1
                updated.ecilyCoins += AppConstants.coinsPerStreak
            } else if daysDiff > 1 {
                if updated.streakFreezeCount > 0 {
                    updated.streakFreezeCount -= 1   // auto-burn a freeze
                } else {
                    updated.streak = 1
                }
            }
        } else {
            updated.streak = 1
        }
        updated.lastActiveDate = now
        await saveUser(updated)
        NotificationManager.shared.scheduleStreakReminder(streakCount: updated.streak)
    }

    func buyStreakFreeze() async {
        guard var updated = user, updated.ecilyCoins >= AppConstants.streakFreezePrice else { return }
        updated.ecilyCoins -= AppConstants.streakFreezePrice
        updated.streakFreezeCount += 1
        await saveUser(updated)
    }

    func toggleWatchlist(symbol: String) async {
        guard var updated = user else { return }
        if updated.watchlist.contains(symbol) {
            updated.watchlist.removeAll { $0 == symbol }
        } else {
            updated.watchlist.append(symbol)
        }
        await saveUser(updated)
    }

    private func calculateLevel(xp: Int) -> Int {
        return max(1, xp / 500 + 1)
    }
}
