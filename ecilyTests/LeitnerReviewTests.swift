//
//  LeitnerReviewTests.swift
//  ecilyTests
//
//  Leitner spaced-repetition scheduling: interval ladder, box advancement /
//  reset in UserViewModel.recordReview, and ReviewQueue due-count capping.
//
//  Safety: recordReview tests construct a real UserViewModel, whose writes
//  are local-only when no Firebase user is signed in (firestoreUID == nil).
//  They are gated on Auth.auth().currentUser == nil so a signed-in simulator
//  can never have junk reviewState keys written to its Firestore document.
//

import Testing
import Foundation
import FirebaseAuth
@testable import ecily

// MARK: - Interval ladder (pure)

struct ReviewIntervalTests {

    @Test func ladderIsOneThreeSevenFourteenThirty() {
        #expect(UserViewModel.reviewIntervalDays(forBox: 1) == 1)
        #expect(UserViewModel.reviewIntervalDays(forBox: 2) == 3)
        #expect(UserViewModel.reviewIntervalDays(forBox: 3) == 7)
        #expect(UserViewModel.reviewIntervalDays(forBox: 4) == 14)
        #expect(UserViewModel.reviewIntervalDays(forBox: 5) == 30)
    }

    @Test func outOfRangeBoxesClampToLadderEnds() {
        #expect(UserViewModel.reviewIntervalDays(forBox: 0) == 1)
        #expect(UserViewModel.reviewIntervalDays(forBox: -3) == 1)
        #expect(UserViewModel.reviewIntervalDays(forBox: 6) == 30)
        #expect(UserViewModel.reviewIntervalDays(forBox: 99) == 30)
    }
}

// MARK: - recordReview box transitions (local-only UserViewModel)

@Suite(.enabled(if: Auth.auth().currentUser == nil,
                "Requires a signed-out simulator so review writes stay in-memory"))
struct RecordReviewTests {

    private func makeVM() -> UserViewModel {
        let vm = UserViewModel()
        vm.user = EcilyUser.newUser(uid: "guest", name: "Test", email: "test@example.com")
        return vm
    }

    /// Calendar-day delta from `from` to the stored nextDue.
    private func dueDays(_ vm: UserViewModel, _ id: String, from: Date) -> Int? {
        guard let due = vm.user?.reviewState[id]?.nextDue else { return nil }
        return Calendar.current.dateComponents([.day], from: from, to: due).day
    }

    @Test func correctAnswersClimbTheBoxesAndCapAtFive() async throws {
        let vm = makeVM()
        let id = "test_q_climb"
        // Unseeded question starts at box 1; each correct answer advances one
        // box and schedules the matching interval: 3 / 7 / 14 / 30 days.
        let expected: [(box: Int, days: Int)] = [(2, 3), (3, 7), (4, 14), (5, 30), (5, 30), (5, 30)]
        for step in expected {
            let before = Date()
            await vm.recordReview(questionID: id, correct: true)
            let state = try #require(vm.user?.reviewState[id])
            #expect(state.box == step.box)
            #expect(dueDays(vm, id, from: before) == step.days)
            #expect(state.missCount == 0)
            #expect(state.lastSeen != nil)
        }
        // Box never exceeds 5 no matter how many correct answers pile up.
        #expect(vm.user?.reviewState[id]?.box == 5)
    }

    @Test func wrongAnswerResetsToBoxOneDueTomorrow() async throws {
        let vm = makeVM()
        let id = "test_q_reset"
        // Climb to box 4 first…
        for _ in 0..<3 { await vm.recordReview(questionID: id, correct: true) }
        #expect(vm.user?.reviewState[id]?.box == 4)

        // …then miss: straight back to box 1, due in 1 day, missCount bumped.
        let before = Date()
        await vm.recordReview(questionID: id, correct: false)
        let state = try #require(vm.user?.reviewState[id])
        #expect(state.box == 1)
        #expect(state.missCount == 1)
        #expect(dueDays(vm, id, from: before) == 1)
    }

    @Test func wrongAnswerOnUnseededQuestionStaysAtBoxOne() async throws {
        let vm = makeVM()
        let id = "test_q_fresh_miss"
        await vm.recordReview(questionID: id, correct: false)
        let state = try #require(vm.user?.reviewState[id])
        #expect(state.box == 1)
        #expect(state.missCount == 1)
    }
}

// MARK: - ReviewQueue selection & capping (pure)

struct ReviewQueueTests {

    private func user(completed: [String]) -> EcilyUser {
        var u = EcilyUser.newUser(uid: "guest", name: "Test", email: "test@example.com")
        u.completedLessons = completed
        return u
    }

    @Test func dueCountCapsAtSessionCap() {
        // 4 completed lessons × 3 bank questions = 12 unseeded cards, all due
        // now — the Home card count must cap at sessionCap (10).
        let u = user(completed: ["bc_01", "bc_02", "bc_03", "bc_04"])
        #expect(ReviewQueue.allCards(for: u).count == 12)
        #expect(ReviewQueue.dueCount(for: u) == ReviewQueue.sessionCap)
        #expect(ReviewQueue.buildSession(for: u).count == ReviewQueue.sessionCap)
    }

    @Test func dueCountBelowCapIsExact() {
        let u = user(completed: ["bc_01"])   // 3 questions, all due now
        #expect(ReviewQueue.dueCount(for: u) == 3)
    }

    @Test func futureScheduledQuestionsAreNotDue() {
        var u = user(completed: ["bc_01"])
        let nextWeek = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
        u.reviewState["bc_01_q1"] = ReviewItemState(box: 3, nextDue: nextWeek,
                                                    lastSeen: Date(), missCount: 0)
        #expect(ReviewQueue.dueCount(for: u) == 2)   // q2 + q3 still due now

        // nextUnlock reports the soonest future due date.
        let unlock = ReviewQueue.nextUnlock(for: u)
        #expect(unlock == nextWeek)
    }

    @Test func sessionTopsUpToMinimumFromUpcoming() {
        // Nothing due now (all scheduled in the future) — buildSession must
        // still surface minSession soonest-due cards rather than an empty run.
        var u = user(completed: ["bc_01", "bc_02"])   // 6 questions
        let cal = Calendar.current
        for (i, lesson) in ["bc_01", "bc_02"].enumerated() {
            for q in LessonQuizBank.quiz(for: lesson) {
                let due = cal.date(byAdding: .day, value: i + 2, to: Date())!
                u.reviewState[q.id] = ReviewItemState(box: 2, nextDue: due,
                                                      lastSeen: Date(), missCount: 0)
            }
        }
        #expect(ReviewQueue.dueCount(for: u) == 0)
        #expect(ReviewQueue.buildSession(for: u).count == ReviewQueue.minSession)
    }
}
