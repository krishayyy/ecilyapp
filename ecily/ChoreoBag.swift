//
//  ChoreoBag.swift
//  ecily
//
//  Cancellable replacement for `DispatchQueue.main.asyncAfter` choreography.
//
//  Views own one bag:
//
//      @StateObject private var choreo = ChoreoBag()
//
//  schedule delayed steps with the same delay they used before:
//
//      choreo.run(after: 0.55) { showConsequence(for: option) }
//
//  and tear everything down on dismissal:
//
//      .onDisappear { choreo.cancelAll() }
//
//  Happy-path behavior is identical to asyncAfter (same delays, same
//  ordering, main-actor execution). The difference is the good one: once the
//  view disappears — or the bag is deallocated — pending steps are cancelled,
//  so haptics, sounds, and state mutations can no longer fire after dismissal.
//

import Combine
import Foundation

@MainActor
final class ChoreoBag: ObservableObject {

    private var tasks: [UUID: Task<Void, Never>] = [:]

    nonisolated init() {}

    /// Schedules `body` on the main actor after `seconds`.
    /// The step is skipped if the bag is cancelled before the delay elapses.
    func run(after seconds: Double, _ body: @escaping @MainActor () -> Void) {
        let id = UUID()
        tasks[id] = Task { [weak self] in
            defer { self?.tasks[id] = nil }
            try? await Task.sleep(nanoseconds: UInt64(max(0, seconds) * 1_000_000_000))
            guard !Task.isCancelled else { return }
            body()
        }
    }

    /// Cancels every pending step. Safe to call repeatedly.
    func cancelAll() {
        for task in tasks.values { task.cancel() }
        tasks.removeAll()
    }

    deinit {
        // Backstop: if the owning view never saw onDisappear, cancellation
        // still happens when SwiftUI releases the StateObject.
        for task in tasks.values { task.cancel() }
    }
}
