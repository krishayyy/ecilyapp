//
//  TeacherDashboardView.swift
//  ecily
//
//  Teacher view: class overview, student progress, compliance tracking, invite code
//

import SwiftUI
import FirebaseFirestore
import CoreImage

// MARK: - Teacher Dashboard View

struct TeacherDashboardView: View {
    @EnvironmentObject var classroomService: ClassroomService
    @EnvironmentObject var userVM: UserViewModel

    @State private var selectedTab: TeacherTab = .dashboard

    enum TeacherTab { case dashboard, students, curriculum, code, settings }

    var body: some View {
        Group {
            if classroomService.isLoading {
                EcilyLoadingView()
            } else if classroomService.classroom == nil {
                TeacherSetupView()
                    .environmentObject(classroomService)
                    .environmentObject(userVM)
            } else {
                teacherTabView
            }
        }
        .task {
            if let uid = userVM.user?.uid {
                await classroomService.loadTeacherClassroom(teacherUID: uid)
            }
        }
    }

    private var teacherTabView: some View {
        TabView(selection: $selectedTab) {
            DashboardTab()
                .tabItem { Label("Dashboard", systemImage: "chart.bar.fill") }
                .tag(TeacherTab.dashboard)

            StudentsTab()
                .tabItem { Label("Students", systemImage: "person.3.fill") }
                .tag(TeacherTab.students)

            CurriculumTab()
                .tabItem { Label("Curriculum", systemImage: "book.fill") }
                .tag(TeacherTab.curriculum)

            CodeTab()
                .tabItem { Label("Code", systemImage: "qrcode") }
                .tag(TeacherTab.code)

            ProfileView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(TeacherTab.settings)
        }
        .tint(EcilyDesign.Colors.gold)
    }
}

// MARK: - Teacher Setup View

struct TeacherSetupView: View {
    @EnvironmentObject var classroomService: ClassroomService
    @EnvironmentObject var userVM: UserViewModel

    @State private var courseName = ""
    @State private var schoolName = ""
    @State private var isCreating = false
    @State private var errorMsg: String?
    @FocusState private var courseNameFocused: Bool

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: EcilyDesign.Spacing.lg) {
                    Spacer().frame(height: EcilyDesign.Spacing.xl)

                    CilyMascotView(size: 80, expression: .happy)

                    VStack(spacing: 6) {
                        Text("Set Up Your Class")
                            .font(EcilyDesign.Fonts.display(26))
                            .foregroundColor(.white)
                        Text("Students will use your code to join.\nYou can track their progress and JumpStart compliance.")
                            .font(EcilyDesign.Fonts.body(14))
                            .foregroundColor(.white.opacity(0.5))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, EcilyDesign.Spacing.xl)

                    VStack(spacing: EcilyDesign.Spacing.md) {
                        // Course name
                        VStack(alignment: .leading, spacing: 6) {
                            Text("COURSE NAME")
                                .font(EcilyDesign.Fonts.body(11, weight: .black))
                                .foregroundColor(.white.opacity(0.3))
                                .tracking(2)
                            TextField("e.g. Period 3 Personal Finance", text: $courseName)
                                .font(EcilyDesign.Fonts.body(15))
                                .foregroundColor(.white)
                                .tint(EcilyDesign.Colors.gold)
                                .focused($courseNameFocused)
                                .padding(14)
                                .background(
                                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                                        .fill(EcilyDesign.Colors.darkCard)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                                                .stroke(courseNameFocused ? EcilyDesign.Colors.gold.opacity(0.5) : EcilyDesign.Colors.darkBorder, lineWidth: 1)
                                        )
                                )
                        }

                        // School name (optional)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("SCHOOL NAME (OPTIONAL)")
                                .font(EcilyDesign.Fonts.body(11, weight: .black))
                                .foregroundColor(.white.opacity(0.3))
                                .tracking(2)
                            TextField("e.g. Lincoln High School", text: $schoolName)
                                .font(EcilyDesign.Fonts.body(15))
                                .foregroundColor(.white)
                                .tint(EcilyDesign.Colors.gold)
                                .padding(14)
                                .background(
                                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                                        .fill(EcilyDesign.Colors.darkCard)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                                                .stroke(EcilyDesign.Colors.darkBorder, lineWidth: 1)
                                        )
                                )
                        }

                        if let err = errorMsg {
                            Text(err)
                                .font(EcilyDesign.Fonts.body(13))
                                .foregroundColor(EcilyDesign.Colors.error)
                                .multilineTextAlignment(.center)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        // Create button
                        Button {
                            guard !courseName.trimmingCharacters(in: .whitespaces).isEmpty else {
                                errorMsg = "Please enter a course name."
                                return
                            }
                            Task {
                                isCreating = true
                                errorMsg = nil
                                let teacher = userVM.user
                                do {
                                    let code = try await classroomService.createClassroom(
                                        teacherUID: teacher?.uid ?? "",
                                        teacherName: teacher?.name ?? "",
                                        teacherEmail: teacher?.email ?? "",
                                        courseName: courseName.trimmingCharacters(in: .whitespaces),
                                        schoolName: schoolName.isEmpty ? nil : schoolName.trimmingCharacters(in: .whitespaces)
                                    )
                                    // Save code to user profile
                                    if var u = userVM.user {
                                        u.ownClassroomCode = code
                                        await userVM.saveUser(u)
                                    }
                                } catch {
                                    errorMsg = "Failed to create class: \(error.localizedDescription)"
                                }
                                isCreating = false
                            }
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                                    .fill(courseName.trimmingCharacters(in: .whitespaces).isEmpty
                                          ? AnyShapeStyle(EcilyDesign.Colors.darkCard)
                                          : AnyShapeStyle(LinearGradient(colors: [EcilyDesign.Colors.gold, EcilyDesign.Colors.goldDeep],
                                                           startPoint: .topLeading, endPoint: .bottomTrailing)))
                                    .frame(height: 58)

                                if isCreating {
                                    ProgressView().tint(EcilyDesign.Colors.darkBase)
                                } else {
                                    HStack(spacing: 8) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(EcilyDesign.Fonts.display(16, weight: .semibold))
                                        Text("Create My Class")
                                            .font(EcilyDesign.Fonts.body(16, weight: .bold))
                                    }
                                    .foregroundColor(courseName.isEmpty ? .white.opacity(0.3) : EcilyDesign.Colors.darkBase)
                                }
                            }
                        }
                        .disabled(isCreating)
                    }
                    .padding(.horizontal, EcilyDesign.Spacing.md)

                    Spacer().frame(height: 60)
                }
            }
        }
        .animation(.spring(response: 0.3), value: errorMsg)
    }
}

// MARK: - Dashboard Tab

private struct DashboardTab: View {
    @EnvironmentObject var classroomService: ClassroomService
    @EnvironmentObject var userVM: UserViewModel

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: EcilyDesign.Spacing.lg) {
                    classHeader
                    classCodeCard
                    classStatsRow
                    complianceGrid
                    Spacer().frame(height: 100)
                }
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.top, EcilyDesign.Spacing.lg)
            }
        }
    }

    // MARK: Header

    private var classHeader: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("YOUR CLASS")
                    .font(EcilyDesign.Fonts.body(11, weight: .black))
                    .foregroundColor(.white.opacity(0.3))
                    .tracking(2)
                Text(userVM.user?.name ?? "Teacher")
                    .font(EcilyDesign.Fonts.display(26))
                    .foregroundColor(.white)
                if let course = classroomService.classroom?.courseName, !course.isEmpty {
                    Text(course)
                        .font(EcilyDesign.Fonts.body(14))
                        .foregroundColor(.white.opacity(0.5))
                }
            }
            Spacer()
            CilyMascotView(size: 48, expression: .happy)
        }
    }

    // MARK: Class Code Card

    private var classCodeCard: some View {
        TeacherCodeCard(
            code: classroomService.classroom?.code ?? "------",
            compact: true
        )
    }

    // MARK: Stats Row

    private var classStatsRow: some View {
        let students = classroomService.students
        let avgPct   = classroomService.avgJumpStartCompletion()
        let met      = classroomService.standardsMet()
        let active   = classroomService.activeThisWeek()

        return HStack(spacing: 10) {
            teacherStat(value: "\(students.count)", label: "Students",  icon: "person.2.fill",        color: EcilyDesign.Colors.xpBlue)
            teacherStat(value: "\(avgPct)%",        label: "Avg Done",  icon: "checkmark.seal.fill",  color: EcilyDesign.Colors.wallStreetGreen)
            teacherStat(value: "\(met)/\(JumpStartStandards.allStandards.count)", label: "Standards", icon: "list.bullet.clipboard", color: EcilyDesign.Colors.gold)
            teacherStat(value: "\(active)",         label: "Active/wk", icon: "flame.fill",           color: EcilyDesign.Colors.streakFire)
        }
    }

    private func teacherStat(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.display(16, weight: .bold))
                .foregroundColor(color)
            Text(value)
                .font(EcilyDesign.Fonts.body(14, weight: .black))
                .foregroundColor(.white)
            Text(label)
                .font(EcilyDesign.Fonts.body(10))
                .foregroundColor(.white.opacity(0.35))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, EcilyDesign.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .fill(EcilyDesign.Colors.darkCard)
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                        .stroke(color.opacity(0.15), lineWidth: 1)
                )
        )
    }

    // MARK: Compliance Grid

    private var complianceGrid: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.sm) {
            Text("JUMPSTART COMPLIANCE")
                .font(EcilyDesign.Fonts.body(11, weight: .black))
                .foregroundColor(.white.opacity(0.3))
                .tracking(2)

            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible())],
                spacing: 10
            ) {
                ForEach(JSTopicArea.allCases, id: \.self) { topic in
                    ComplianceCell(topic: topic, pct: classroomService.topicAverage(for: topic))
                }
            }
        }
    }
}

// MARK: - Students Tab

private struct StudentsTab: View {
    @EnvironmentObject var classroomService: ClassroomService
    @State private var selectedStudent: EcilyUser?

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Text("STUDENTS")
                        .font(EcilyDesign.Fonts.body(11, weight: .black))
                        .foregroundColor(.white.opacity(0.3))
                        .tracking(2)
                    Spacer()
                    Text("\(classroomService.students.count)")
                        .font(EcilyDesign.Fonts.body(13, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.gold)
                    if !classroomService.students.isEmpty {
                        ShareLink(
                            item: csvFile,
                            preview: SharePreview("Class Progress \(dateString).csv")
                        ) {
                            Image(systemName: "square.and.arrow.up")
                                .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                                .foregroundColor(EcilyDesign.Colors.gold)
                                .padding(.leading, 8)
                        }
                    }
                }
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.top, EcilyDesign.Spacing.lg)
                .padding(.bottom, EcilyDesign.Spacing.sm)

                if classroomService.students.isEmpty {
                    emptyStudentsPlaceholder
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 10) {
                            ForEach(classroomService.students) { student in
                                StudentRow(
                                    student: student,
                                    pct: classroomService.jumpStartCompletionFor(student: student)
                                )
                                .onTapGesture {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    selectedStudent = student
                                }
                            }
                            Spacer().frame(height: 100)
                        }
                        .padding(.horizontal, EcilyDesign.Spacing.md)
                    }
                }
            }
        }
        .sheet(item: $selectedStudent) { student in
            StudentDetailSheet(student: student)
                .environmentObject(classroomService)
                .presentationDragIndicator(.visible)
        }
    }

    private var emptyStudentsPlaceholder: some View {
        VStack(spacing: EcilyDesign.Spacing.md) {
            Spacer()
            CilyMascotView(size: 72, expression: .thinking)
            Text("No students yet")
                .font(EcilyDesign.Fonts.display(20))
                .foregroundColor(.white)
            Text("Share your class code so students can join.")
                .font(EcilyDesign.Fonts.body(14))
                .foregroundColor(.white.opacity(0.4))
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(.horizontal, EcilyDesign.Spacing.xl)
    }

    // MARK: - CSV export

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }

    /// Builds a CSV file URL on demand (refreshed each render).
    private var csvFile: URL {
        let header = "Name,Email,Level,XP,Streak,Lessons Completed,Jump$tart %,Last Active"
        let rows = classroomService.students.map { s -> String in
            let pct = Int(classroomService.jumpStartCompletionFor(student: s))
            let last = s.lastActiveDate.map {
                let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; return f.string(from: $0)
            } ?? "—"
            let safeName = s.name.replacingOccurrences(of: ",", with: " ")
            return "\(safeName),\(s.email),\(s.level),\(s.xp),\(s.streak),\(s.completedLessons.count),\(pct),\(last)"
        }
        let csv = ([header] + rows).joined(separator: "\n")
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("ecily-class-\(dateString).csv")
        try? csv.data(using: .utf8)?.write(to: url, options: .atomic)
        return url
    }
}

// MARK: - Code Tab

private struct CodeTab: View {
    @EnvironmentObject var classroomService: ClassroomService

    @State private var showAddClass = false

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: EcilyDesign.Spacing.lg) {
                    Spacer().frame(height: EcilyDesign.Spacing.xl)

                    CilyMascotView(size: 72, expression: .happy)

                    Text("Share Your Class Code")
                        .font(EcilyDesign.Fonts.display(24))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    // Class switcher (when teacher has multiple)
                    if classroomService.classrooms.count > 1 {
                        ClassroomSwitcher()
                            .padding(.horizontal, EcilyDesign.Spacing.md)
                    }

                    Text("Students enter this code on the onboarding screen to join your class.")
                        .font(EcilyDesign.Fonts.body(14))
                        .foregroundColor(.white.opacity(0.5))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, EcilyDesign.Spacing.xl)

                    TeacherCodeCard(
                        code: classroomService.classroom?.code ?? "------",
                        compact: false
                    )
                    .padding(.horizontal, EcilyDesign.Spacing.md)

                    // Add another class
                    Button {
                        showAddClass = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus.circle.fill")
                                .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                            Text("Add Another Class / Period")
                                .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                        }
                        .foregroundColor(EcilyDesign.Colors.gold)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            Capsule()
                                .stroke(EcilyDesign.Colors.gold.opacity(0.4), lineWidth: 1)
                        )
                    }

                    // QR code
                    VStack(spacing: EcilyDesign.Spacing.sm) {
                        if let code = classroomService.classroom?.code,
                           let img = qrImage(from: code) {
                            Image(uiImage: img)
                                .interpolation(.none)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 180, height: 180)
                                .clipShape(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md))
                        } else {
                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                                .fill(EcilyDesign.Colors.darkCard)
                                .frame(width: 180, height: 180)
                                .overlay(Image(systemName: "qrcode").font(EcilyDesign.Fonts.display(64)).foregroundColor(.white.opacity(0.15)))
                        }
                        Text("Scan to join class")
                            .font(EcilyDesign.Fonts.body(12))
                            .foregroundColor(.white.opacity(0.45))
                    }

                    ShareLink(
                        item: "Join my Ecily class! Enter code \(classroomService.classroom?.code ?? "") in the app.",
                        subject: Text("Join my Ecily Finance Class"),
                        message: Text("Download Ecily and use code \(classroomService.classroom?.code ?? "") to join.")
                    ) {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.arrow.up")
                                .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                            Text("Share Code")
                                .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                        }
                        .foregroundColor(EcilyDesign.Colors.darkBase)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                                .fill(EcilyDesign.Colors.gold)
                        )
                        .padding(.horizontal, EcilyDesign.Spacing.md)
                    }

                    Spacer().frame(height: 100)
                }
            }
        }
        .sheet(isPresented: $showAddClass) {
            TeacherSetupView()
                .environmentObject(classroomService)
                .presentationDragIndicator(.visible)
        }
    }
}

// MARK: - Classroom Switcher (multi-class teachers)

private struct ClassroomSwitcher: View {
    @EnvironmentObject var classroomService: ClassroomService

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(classroomService.classrooms) { room in
                    Button {
                        Task { await classroomService.switchActiveClassroom(to: room.code) }
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(room.courseName)
                                .font(EcilyDesign.Fonts.display(12, weight: .bold))
                                .foregroundColor(classroomService.classroom?.code == room.code ? .black : .white)
                                .lineLimit(1)
                            Text("\(room.studentCount) students")
                                .font(EcilyDesign.Fonts.display(10))
                                .foregroundColor(classroomService.classroom?.code == room.code ? .black.opacity(0.6) : .white.opacity(0.4))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(classroomService.classroom?.code == room.code
                                      ? EcilyDesign.Colors.gold
                                      : EcilyDesign.Colors.darkCard)
                                .overlay(
                                    Capsule()
                                        .stroke(EcilyDesign.Colors.gold.opacity(0.25), lineWidth: 1)
                                )
                        )
                    }
                }
            }
            .padding(.horizontal, 4)
        }
    }
}

// MARK: - Reusable Code Card

struct TeacherCodeCard: View {
    let code: String
    let compact: Bool

    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.sm) {
            Text("YOUR CLASS CODE")
                .font(EcilyDesign.Fonts.body(11, weight: .black))
                .foregroundColor(.white.opacity(0.3))
                .tracking(2)

            ZStack {
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg)
                    .fill(
                        LinearGradient(
                            colors: [EcilyDesign.Colors.gold.opacity(0.18), EcilyDesign.Colors.darkCard],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg)
                            .stroke(EcilyDesign.Colors.gold.opacity(0.35), lineWidth: 1)
                    )

                VStack(spacing: compact ? EcilyDesign.Spacing.sm : EcilyDesign.Spacing.md) {
                    Text(formattedCode)
                        .font(.system(size: compact ? 32 : 44, weight: .black, design: .rounded))
                        .foregroundColor(EcilyDesign.Colors.gold)
                        .tracking(compact ? 6 : 10)

                    if !compact {
                        Text("Share this code with your students")
                            .font(EcilyDesign.Fonts.body(13))
                            .foregroundColor(.white.opacity(0.45))
                    }

                    Button(action: copyCode) {
                        HStack(spacing: 6) {
                            Image(systemName: copied ? "checkmark" : "doc.on.doc.fill")
                                .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                            Text(copied ? "Copied!" : "Copy Code")
                                .font(EcilyDesign.Fonts.body(13, weight: .semibold))
                        }
                        .foregroundColor(copied ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.gold)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill((copied ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.gold).opacity(0.12))
                                .overlay(
                                    Capsule()
                                        .stroke((copied ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.gold).opacity(0.3), lineWidth: 1)
                                )
                        )
                    }
                }
                .padding(compact ? EcilyDesign.Spacing.md : EcilyDesign.Spacing.lg)
            }
        }
    }

    private var formattedCode: String {
        guard code.count == 6 else { return code }
        let mid = code.index(code.startIndex, offsetBy: 3)
        return "\(code[..<mid]) \(code[mid...])"
    }

    private func copyCode() {
        UIPasteboard.general.string = code
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        withAnimation { copied = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation { copied = false }
        }
    }
}

// MARK: - Compliance Cell

private struct ComplianceCell: View {
    let topic: JSTopicArea
    let pct: Double  // 0…1

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(topic.shortCode)
                    .font(EcilyDesign.Fonts.mono(13, weight: .black))
                    .foregroundColor(topicColor)
                Spacer()
                Text("\(Int(pct * 100))%")
                    .font(EcilyDesign.Fonts.body(12, weight: .bold))
                    .foregroundColor(.white.opacity(0.6))
            }

            Text(topic.rawValue)
                .font(EcilyDesign.Fonts.body(12, weight: .semibold))
                .foregroundColor(.white)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.07))
                        .frame(height: 5)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(topicColor)
                        .frame(width: geo.size.width * min(pct, 1.0), height: 5)
                        .animation(.spring(response: 0.6, dampingFraction: 0.78), value: pct)
                }
            }
            .frame(height: 5)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .fill(EcilyDesign.Colors.darkCard)
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                        .stroke(topicColor.opacity(0.15), lineWidth: 1)
                )
        )
    }

    private var topicColor: Color {
        switch topic {
        case .earningIncome:           return EcilyDesign.Colors.jobOrange
        case .spendingAndSaving:       return EcilyDesign.Colors.budgetTeal
        case .creditAndDebt:           return EcilyDesign.Colors.creditPink
        case .investing:               return EcilyDesign.Colors.wallStreetGreen
        case .managingRisk:            return EcilyDesign.Colors.cryptoPurple
        case .financialDecisionMaking: return EcilyDesign.Colors.gold
        }
    }
}

// MARK: - Student Row

private struct StudentRow: View {
    let student: EcilyUser
    let pct: Double  // 0…100

    var body: some View {
        HStack(spacing: EcilyDesign.Spacing.md) {
            CilyMascotView(size: 36, expression: expressionForStreak(student.streak))
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(student.name)
                        .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    if student.currentLessonID != nil {
                        // Live indicator
                        Circle()
                            .fill(EcilyDesign.Colors.success)
                            .frame(width: 6, height: 6)
                            .shadow(color: EcilyDesign.Colors.success, radius: 4)
                    }
                }

                if let lessonID = student.currentLessonID,
                   let title = lessonTitle(for: lessonID) {
                    Text("On: \(title)")
                        .font(EcilyDesign.Fonts.body(10))
                        .foregroundColor(EcilyDesign.Colors.success)
                        .lineLimit(1)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2).fill(Color.white.opacity(0.07)).frame(height: 4)
                        RoundedRectangle(cornerRadius: 2)
                            .fill(EcilyDesign.Colors.wallStreetGreen)
                            .frame(width: geo.size.width * min(pct / 100.0, 1.0), height: 4)
                    }
                }
                .frame(height: 4)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                HStack(spacing: 3) {
                    Image(systemName: "bolt.fill")
                        .font(EcilyDesign.Fonts.display(10))
                        .foregroundColor(EcilyDesign.Colors.xpBlue)
                    Text("Lv\(student.level)")
                        .font(EcilyDesign.Fonts.body(11, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.xpBlue)
                }

                HStack(spacing: 3) {
                    Image(systemName: "flame.fill")
                        .font(EcilyDesign.Fonts.display(10))
                        .foregroundColor(EcilyDesign.Colors.streakFire)
                    Text("\(student.streak)d")
                        .font(EcilyDesign.Fonts.body(11))
                        .foregroundColor(.white.opacity(0.5))
                }

                Text("\(Int(pct))%")
                    .font(EcilyDesign.Fonts.mono(11, weight: .bold))
                    .foregroundColor(.white.opacity(0.4))
            }

            Image(systemName: "chevron.right")
                .font(EcilyDesign.Fonts.display(11))
                .foregroundColor(.white.opacity(0.2))
        }
        .padding(EcilyDesign.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .fill(EcilyDesign.Colors.darkCard)
        )
    }

    private func expressionForStreak(_ streak: Int) -> CilyExpression {
        if streak >= 7 { return .hype }
        if streak >= 3 { return .happy }
        return .thinking
    }

    private func lessonTitle(for lessonID: String) -> String? {
        for world in Curriculum.worlds {
            if let l = world.lessons.first(where: { $0.id == lessonID }) {
                return l.title
            }
        }
        return nil
    }
}

// MARK: - Student Detail Sheet

struct StudentDetailSheet: View {
    let student: EcilyUser
    @EnvironmentObject var classroomService: ClassroomService
    @Environment(\.dismiss) private var dismiss
    @State private var showRemoveConfirm = false

    private var joinedText: String {
        let fmt = DateFormatter()
        fmt.dateStyle = .medium
        return fmt.string(from: student.joinDate)
    }

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: EcilyDesign.Spacing.lg) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 40, height: 5)
                        .padding(.top, EcilyDesign.Spacing.sm)

                    VStack(spacing: EcilyDesign.Spacing.sm) {
                        CilyMascotView(size: 64, expression: .happy)
                        Text(student.name)
                            .font(EcilyDesign.Fonts.display(22))
                            .foregroundColor(.white)
                        HStack(spacing: EcilyDesign.Spacing.md) {
                            badgeChip(icon: "bolt.fill",  text: "Level \(student.level)",      color: EcilyDesign.Colors.xpBlue)
                            badgeChip(icon: "flame.fill", text: "\(student.streak) day streak", color: EcilyDesign.Colors.streakFire)
                            badgeChip(icon: "star.fill",  text: "\(student.xp) XP",             color: EcilyDesign.Colors.gold)
                        }
                        Text("Joined \(joinedText)")
                            .font(EcilyDesign.Fonts.body(12))
                            .foregroundColor(.white.opacity(0.35))
                    }

                    standardsBreakdown
                    xpByWorld

                    Button {
                        showRemoveConfirm = true
                    } label: {
                        Text("Remove from Class")
                            .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                            .foregroundColor(EcilyDesign.Colors.error)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                                    .fill(EcilyDesign.Colors.error.opacity(0.08))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                                            .stroke(EcilyDesign.Colors.error.opacity(0.25), lineWidth: 1)
                                    )
                            )
                    }

                    Spacer().frame(height: 60)
                }
                .padding(.horizontal, EcilyDesign.Spacing.md)
            }
        }
        .confirmationDialog(
            "Remove \(student.name) from class?",
            isPresented: $showRemoveConfirm,
            titleVisibility: .visible
        ) {
            Button("Remove", role: .destructive) {
                Task {
                    try? await classroomService.removeStudent(uid: student.uid)
                    dismiss()
                }
            }
        }
    }

    // MARK: Standards Breakdown

    private var standardsBreakdown: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.sm) {
            detailSectionHeader("JUMPSTART STANDARDS")

            ForEach(JSTopicArea.allCases, id: \.self) { topic in
                let topicStandards = JumpStartStandards.allStandards.filter { $0.topicArea == topic }
                VStack(alignment: .leading, spacing: 6) {
                    Text(topic.rawValue)
                        .font(EcilyDesign.Fonts.body(13, weight: .bold))
                        .foregroundColor(.white.opacity(0.7))

                    ForEach(topicStandards) { standard in
                        let done = student.completedLessons.contains(where: {
                            standard.coveringLessonIDs.contains($0)
                        })
                        HStack(spacing: 8) {
                            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                                .font(EcilyDesign.Fonts.display(14))
                                .foregroundColor(done ? EcilyDesign.Colors.wallStreetGreen : .white.opacity(0.2))
                            Text(standard.competencyStatement)
                                .font(EcilyDesign.Fonts.body(12))
                                .foregroundColor(done ? .white : .white.opacity(0.4))
                                .lineLimit(2)
                            Spacer()
                            Text(standard.id)
                                .font(EcilyDesign.Fonts.mono(10))
                                .foregroundColor(.white.opacity(0.2))
                        }
                    }
                }
                .padding(EcilyDesign.Spacing.md)
                .background(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                        .fill(EcilyDesign.Colors.darkCard)
                )
            }
        }
    }

    // MARK: XP by World

    private var xpByWorld: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.sm) {
            detailSectionHeader("XP BY WORLD")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(Curriculum.worlds, id: \.id) { world in
                    let progress = student.worldProgress[world.id]
                    let xp = progress?.totalXP ?? 0
                    let completed = progress?.completedLessons.count ?? 0

                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Image(systemName: world.icon)
                                .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                                .foregroundColor(world.accentColor)
                            Spacer()
                            Text("\(completed)/\(world.lessons.count)")
                                .font(EcilyDesign.Fonts.body(10))
                                .foregroundColor(.white.opacity(0.35))
                        }
                        Text(world.name)
                            .font(EcilyDesign.Fonts.body(11, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Text("\(xp) XP")
                            .font(EcilyDesign.Fonts.mono(12, weight: .bold))
                            .foregroundColor(world.accentColor)
                    }
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                            .fill(EcilyDesign.Colors.darkCard)
                    )
                }
            }
        }
    }

    // MARK: Helpers

    private func detailSectionHeader(_ text: String) -> some View {
        Text(text)
            .font(EcilyDesign.Fonts.body(11, weight: .black))
            .foregroundColor(.white.opacity(0.3))
            .tracking(2)
    }

    private func badgeChip(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.display(11))
                .foregroundColor(color)
            Text(text)
                .font(EcilyDesign.Fonts.body(12, weight: .semibold))
                .foregroundColor(color)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            Capsule()
                .fill(color.opacity(0.1))
                .overlay(Capsule().stroke(color.opacity(0.25), lineWidth: 1))
        )
    }
}

// MARK: - QR Code Helper

private func qrImage(from code: String) -> UIImage? {
    guard let data = code.data(using: .utf8),
          let filter = CIFilter(name: "CIQRCodeGenerator") else { return nil }
    filter.setValue(data, forKey: "inputMessage")
    filter.setValue("H", forKey: "inputCorrectionLevel")
    guard let ciImage = filter.outputImage else { return nil }
    let scaled = ciImage.transformed(by: CGAffineTransform(scaleX: 10, y: 10))
    return UIImage(ciImage: scaled)
}

// MARK: - Curriculum Tab

struct CurriculumTab: View {
    @EnvironmentObject var classroomService: ClassroomService
    @State private var selectedTopic: JSTopicArea? = nil
    @State private var expandedWorld: String? = nil

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: EcilyDesign.Spacing.lg) {
                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Full Curriculum")
                            .font(EcilyDesign.Fonts.display(28, weight: .black))
                            .foregroundColor(.white)
                        Text("\(JumpStartStandards.allStandards.count) Jump$tart standards across 8 worlds")
                            .font(EcilyDesign.Fonts.display(14))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .padding(.horizontal, EcilyDesign.Spacing.md)
                    .padding(.top, EcilyDesign.Spacing.sm)

                    // Worlds section
                    VStack(alignment: .leading, spacing: 8) {
                        Text("WORLDS")
                            .font(EcilyDesign.Fonts.display(11, weight: .black))
                            .foregroundColor(.white.opacity(0.4))
                            .padding(.horizontal, EcilyDesign.Spacing.md)

                        ForEach(Curriculum.worlds, id: \.id) { world in
                            WorldRow(
                                world: world,
                                isExpanded: expandedWorld == world.id,
                                onTap: {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                                        expandedWorld = expandedWorld == world.id ? nil : world.id
                                    }
                                }
                            )
                        }
                    }

                    // Standards by topic
                    VStack(alignment: .leading, spacing: 8) {
                        Text("JUMP$TART STANDARDS BY TOPIC")
                            .font(EcilyDesign.Fonts.display(11, weight: .black))
                            .foregroundColor(.white.opacity(0.4))
                            .padding(.horizontal, EcilyDesign.Spacing.md)
                            .padding(.top, EcilyDesign.Spacing.md)

                        ForEach(JSTopicArea.allCases, id: \.self) { topic in
                            TopicSection(topic: topic)
                        }
                    }

                    Spacer(minLength: 60)
                }
            }
        }
    }
}

private struct WorldRow: View {
    let world: World
    let isExpanded: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button(action: onTap) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(world.accentColor)
                            .frame(width: 42, height: 42)
                        Image(systemName: world.icon)
                            .font(EcilyDesign.Fonts.display(18, weight: .bold))
                            .foregroundColor(.white)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(world.name)
                            .font(EcilyDesign.Fonts.display(15, weight: .bold))
                            .foregroundColor(.white)
                        Text("\(world.lessons.count) lessons · \(world.subtitle)")
                            .font(EcilyDesign.Fonts.display(12))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundColor(.white.opacity(0.3))
                }
                .padding(EcilyDesign.Spacing.md)
            }

            if isExpanded {
                VStack(alignment: .leading, spacing: 6) {
                    Divider().background(EcilyDesign.Colors.darkBorder)
                    ForEach(Array(world.lessons.enumerated()), id: \.offset) { idx, lesson in
                        HStack(spacing: 10) {
                            Text("\(idx + 1).")
                                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                                .foregroundColor(world.accentColor)
                                .frame(width: 22, alignment: .leading)
                            Text(lesson.title)
                                .font(EcilyDesign.Fonts.display(13))
                                .foregroundColor(.white.opacity(0.85))
                                .lineLimit(2)
                            Spacer()
                            Text("\(lesson.xpReward) XP")
                                .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                                .foregroundColor(.white.opacity(0.35))
                        }
                        .padding(.horizontal, EcilyDesign.Spacing.md)
                        .padding(.vertical, 6)
                    }
                    Spacer().frame(height: 8)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .fill(EcilyDesign.Colors.darkCard)
                .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                    .stroke(EcilyDesign.Colors.darkBorder, lineWidth: 1))
        )
        .padding(.horizontal, EcilyDesign.Spacing.md)
    }
}

private struct TopicSection: View {
    let topic: JSTopicArea

    private var standards: [JSStandard] {
        JumpStartStandards.allStandards.filter { $0.topicArea == topic }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text(topic.shortCode)
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .foregroundColor(.black)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(EcilyDesign.Colors.gold))
                Text(topicDisplayName(topic))
                    .font(EcilyDesign.Fonts.display(14, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
                Text("\(standards.count)")
                    .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)

            VStack(spacing: 4) {
                ForEach(standards) { std in
                    HStack(alignment: .top, spacing: 8) {
                        Text(std.id)
                            .font(EcilyDesign.Fonts.display(10, weight: .bold))
                            .foregroundColor(EcilyDesign.Colors.gold)
                            .frame(width: 56, alignment: .leading)
                        Text(std.competencyStatement)
                            .font(EcilyDesign.Fonts.display(12))
                            .foregroundColor(.white.opacity(0.78))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, EcilyDesign.Spacing.md)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(EcilyDesign.Colors.darkCard.opacity(0.5))
                    )
                }
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
        }
        .padding(.bottom, 8)
    }

    private func topicDisplayName(_ t: JSTopicArea) -> String {
        switch t {
        case .earningIncome:          return "Earning Income"
        case .spendingAndSaving:      return "Spending & Saving"
        case .creditAndDebt:          return "Credit & Debt"
        case .investing:              return "Investing"
        case .managingRisk:           return "Managing Risk"
        case .financialDecisionMaking:return "Financial Decision Making"
        }
    }

}
