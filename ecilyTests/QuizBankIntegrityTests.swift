//
//  QuizBankIntegrityTests.swift
//  ecilyTests
//
//  Integrity sweep over the entire LessonQuizBank, enumerated through the
//  Curriculum (the same path ReviewQueue and the lesson player use): every
//  question must be answerable, explainable, and uniquely identified.
//

import Testing
import Foundation
@testable import ecily

struct QuizBankIntegrityTests {

    private var allLessonIDs: [String] {
        Curriculum.worlds.flatMap { $0.lessons.map(\.id) }
    }

    @Test func bankIsNonEmptyAndReachableFromCurriculum() {
        let total = allLessonIDs.reduce(0) { $0 + LessonQuizBank.quiz(for: $1).count }
        #expect(total > 0, "Curriculum lesson IDs reach zero quiz questions — bank keys and lesson IDs have diverged")
    }

    @Test func everyQuestionHasANonEmptyExplanation() {
        for lessonID in allLessonIDs {
            for q in LessonQuizBank.quiz(for: lessonID) {
                #expect(!q.explanation.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                        "Question \(q.id) in \(lessonID) has an empty explanation")
            }
        }
    }

    @Test func everyQuestionHasAtLeastTwoOptions() {
        for lessonID in allLessonIDs {
            for q in LessonQuizBank.quiz(for: lessonID) {
                #expect(q.options.count >= 2,
                        "Question \(q.id) in \(lessonID) has only \(q.options.count) option(s)")
            }
        }
    }

    @Test func everyCorrectIndexIsInRange() {
        for lessonID in allLessonIDs {
            for q in LessonQuizBank.quiz(for: lessonID) {
                #expect((0..<q.options.count).contains(q.correctIndex),
                        "Question \(q.id) in \(lessonID): correctIndex \(q.correctIndex) out of range for \(q.options.count) options")
            }
        }
    }

    @Test func noDuplicateQuestionIDsAcrossTheBank() {
        var seen: Set<String> = []
        for lessonID in allLessonIDs {
            for q in LessonQuizBank.quiz(for: lessonID) {
                #expect(seen.insert(q.id).inserted,
                        "Duplicate question ID \(q.id) (second hit in \(lessonID)) — duplicate IDs corrupt Leitner reviewState")
            }
        }
    }

    @Test func optionExplanationsWhenPresentMatchOptionCount() {
        // optionExplanations is documented as parallel to options — a length
        // mismatch would index out of bounds when a wrong answer is picked.
        for lessonID in allLessonIDs {
            for q in LessonQuizBank.quiz(for: lessonID) {
                if let perOption = q.optionExplanations {
                    #expect(perOption.count == q.options.count,
                            "Question \(q.id) in \(lessonID): \(perOption.count) optionExplanations for \(q.options.count) options")
                }
            }
        }
    }
}
