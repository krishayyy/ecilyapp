//
//  CurriculumPrerequisiteTests.swift
//  ecilyTests
//
//  World prerequisite layer (Curriculum.isWorldUnlocked / lockReason):
//  no-prereq worlds are always open, gated worlds need every CORE lesson of
//  their prerequisite world, the grandfather clause keeps already-started
//  worlds open forever, and every lock carries real explanation copy.
//

import Testing
import Foundation
@testable import ecily

struct CurriculumPrerequisiteTests {

    // MARK: - Helpers

    private func world(_ id: String) throws -> World {
        try #require(Curriculum.worlds.first { $0.id == id },
                     "Curriculum no longer contains world '\(id)'")
    }

    private func coreLessonIDs(of worldID: String) throws -> [String] {
        try world(worldID).lessons.filter { $0.type == .core }.map(\.id)
    }

    // MARK: - Prerequisite table integrity

    @Test func prerequisiteTableReferencesRealWorldsOnly() {
        let ids = Set(Curriculum.worlds.map(\.id))
        for (worldID, prereq) in Curriculum.worldPrerequisites {
            #expect(ids.contains(worldID), "Prereq table gates unknown world '\(worldID)'")
            #expect(ids.contains(prereq.worldID), "Prereq table points at unknown world '\(prereq.worldID)'")
            #expect(worldID != prereq.worldID, "'\(worldID)' cannot be its own prerequisite")
        }
    }

    @Test func everyPrerequisiteWorldHasCoreLessonsToComplete() throws {
        // If a prerequisite world had zero core lessons, allSatisfy on an
        // empty list would silently unlock everything — the gate would be
        // decorative. Catch that drift here.
        for (worldID, prereq) in Curriculum.worldPrerequisites {
            let cores = try coreLessonIDs(of: prereq.worldID)
            #expect(!cores.isEmpty,
                    "'\(prereq.worldID)' (gating '\(worldID)') has no core lessons — the lock is vacuous")
        }
    }

    // MARK: - No-prereq worlds are always unlocked

    @Test func worldsWithoutPrerequisitesAreOpenFromDayOne() {
        let gated = Set(Curriculum.worldPrerequisites.keys)
        for world in Curriculum.worlds where !gated.contains(world.id) {
            #expect(Curriculum.isWorldUnlocked(world, completedLessonIDs: []),
                    "'\(world.id)' has no prerequisite and must be unlocked with zero progress")
        }
    }

    @Test func budgetCityAndFirstJobAreEntryPoints() throws {
        // The two roots of the prerequisite graph must never be gated.
        #expect(Curriculum.isWorldUnlocked(try world("budget_city"), completedLessonIDs: []))
        #expect(Curriculum.isWorldUnlocked(try world("first_job"), completedLessonIDs: []))
    }

    // MARK: - Wall Street ← Budget City core lessons

    @Test func wallStreetIsLockedForAFreshLearner() throws {
        #expect(!Curriculum.isWorldUnlocked(try world("wall_street"), completedLessonIDs: []))
    }

    @Test func wallStreetStaysLockedOneCoreLessonShort() throws {
        let cores = try coreLessonIDs(of: "budget_city")
        let allButOne = Array(cores.dropLast())
        #expect(!Curriculum.isWorldUnlocked(try world("wall_street"),
                                            completedLessonIDs: allButOne),
                "Missing one Budget City core lesson must keep Wall Street locked")
    }

    @Test func wallStreetUnlocksWhenBudgetCityCoreIsComplete() throws {
        let cores = try coreLessonIDs(of: "budget_city")
        #expect(Curriculum.isWorldUnlocked(try world("wall_street"),
                                           completedLessonIDs: cores))
    }

    @Test func nonCoreBudgetCityLessonsAreNotRequired() throws {
        // Completing every CORE lesson unlocks Wall Street even when bonus /
        // non-core Budget City lessons are untouched (cores-only contract).
        let budgetCity = try world("budget_city")
        let cores = try coreLessonIDs(of: "budget_city")
        let nonCore = budgetCity.lessons.filter { $0.type != .core }
        guard !nonCore.isEmpty else { return }   // nothing non-core to prove with
        #expect(Curriculum.isWorldUnlocked(try world("wall_street"),
                                           completedLessonIDs: cores))
    }

    @Test func unrelatedLessonsDoNotUnlockWallStreet() throws {
        // A pile of completions from OTHER worlds proves nothing about
        // Budget City readiness.
        let taxTownIDs = try world("tax_town").lessons.map(\.id)
        #expect(!Curriculum.isWorldUnlocked(try world("wall_street"),
                                            completedLessonIDs: taxTownIDs))
    }

    // MARK: - Every gate honors its own prerequisite

    @Test func everyGatedWorldUnlocksWithItsPrereqCoresAndOnlyThen() throws {
        for (worldID, prereq) in Curriculum.worldPrerequisites {
            let gated = try world(worldID)
            let cores = try coreLessonIDs(of: prereq.worldID)
            #expect(!Curriculum.isWorldUnlocked(gated, completedLessonIDs: []),
                    "'\(worldID)' must start locked")
            #expect(Curriculum.isWorldUnlocked(gated, completedLessonIDs: cores),
                    "'\(worldID)' must open once '\(prereq.worldID)' cores are done")
        }
    }

    // MARK: - Grandfather clause

    @Test func aStartedWorldStaysUnlockedWithoutThePrerequisite() throws {
        // One completed Wall Street lesson — from before the gate existed —
        // must keep Wall Street open even with zero Budget City progress.
        let wallStreet = try world("wall_street")
        let firstLesson = try #require(wallStreet.lessons.first?.id)
        #expect(Curriculum.isWorldUnlocked(wallStreet, completedLessonIDs: [firstLesson]),
                "Grandfather clause: never lock someone out mid-journey")
    }

    @Test func grandfatherClauseHoldsForEveryGatedWorld() throws {
        for (worldID, _) in Curriculum.worldPrerequisites {
            let gated = try world(worldID)
            guard let anyLesson = gated.lessons.first?.id else { continue }
            #expect(Curriculum.isWorldUnlocked(gated, completedLessonIDs: [anyLesson]),
                    "'\(worldID)' with prior progress must stay unlocked")
        }
    }

    // MARK: - Lock reason copy

    @Test func everyGatedWorldExplainsItsLock() {
        for worldID in Curriculum.worldPrerequisites.keys {
            let reason = Curriculum.lockReason(for: worldID)
            #expect(reason?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false,
                    "Locked world '\(worldID)' has no lock copy to show")
        }
    }

    @Test func ungatedWorldsHaveNoLockReason() {
        let gated = Set(Curriculum.worldPrerequisites.keys)
        for world in Curriculum.worlds where !gated.contains(world.id) {
            #expect(Curriculum.lockReason(for: world.id) == nil,
                    "'\(world.id)' is ungated but reports lock copy")
        }
    }

    @Test func lockReasonNamesThePrerequisiteWorld() throws {
        // The copy must actually tell the learner WHERE to go: each reason
        // should mention its prerequisite world by name.
        for (worldID, prereq) in Curriculum.worldPrerequisites {
            let prereqName = try world(prereq.worldID).name
            let reason = try #require(Curriculum.lockReason(for: worldID))
            #expect(reason.localizedCaseInsensitiveContains(prereqName),
                    "Lock copy for '\(worldID)' never names '\(prereqName)'")
        }
    }
}
