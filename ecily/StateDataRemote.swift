//
//  StateDataRemote.swift
//  ecily
//
//  Remote override layer for the VOLATILE half of the 50-state fact layer —
//  the figures that step every January (minimum wages, tax-rate figures).
//  Stable/structural facts (work-permit rules, curriculum mandates, PFL
//  profiles) stay compiled in StatePFLData.swift / USState.swift.
//
//  Design (no new SDK — plain URLSession + a JSON payload):
//    1. On launch, a previously validated payload is loaded from the disk
//       cache in Application Support (instant, offline-safe).
//    2. A background fetch pulls the latest payload from
//       AppConstants.stateDataOverrideURL (served by cloudflare-worker/
//       at /state-data/v1.json with long cache headers + ETag).
//    3. The payload is validated at the boundary: schema version, a
//       verifiedAsOf vintage that is >= the compiled one, known state keys,
//       and sanity bounds on every figure.
//    4. Only a fully valid payload is atomically persisted and swapped in.
//
//  Failure policy: compiled data ALWAYS wins. Any decode, validation,
//  network, or disk error is a non-event — never a crash, never a partial
//  apply. The override is all-or-nothing per payload.
//

import Foundation
import Combine

// MARK: - Override Payload

/// The versioned JSON document served from the edge. Carries per-state
/// overrides for volatile figures only, keyed by `USState.rawValue`.
/// Every field per state is optional — a payload may refresh just the
/// states that actually changed.
struct StateDataOverridePayload: Codable, Equatable, Sendable {

    struct StateFigures: Codable, Equatable, Sendable {
        /// Hourly minimum wage in dollars (e.g. 16.90).
        let minimumWage: Double?
        /// Display string matching the compiled format (e.g. "4.25% flat").
        let stateIncomeTaxRate: String?
        /// Display string matching the compiled format (e.g. "6% + local").
        let salesTaxRate: String?
    }

    /// Must equal `StateDataValidator.supportedSchemaVersion`.
    let schemaVersion: Int
    /// Human-readable vintage stamp, "MMMM yyyy" (e.g. "January 2027").
    /// Must parse and be >= the compiled `StatePFLData.verifiedAsOf`.
    let verifiedAsOf: String
    /// Overrides keyed by `USState.rawValue` ("california", "newYork", …).
    let states: [String: StateFigures]
}

// MARK: - Validation

enum StateDataValidationError: Error, Equatable {
    case unsupportedSchemaVersion(Int)
    case unparseableVerifiedAsOf(String)
    case staleVerifiedAsOf(payload: String, compiled: String)
    case emptyStates
    case unknownState(String)
    case minimumWageOutOfBounds(state: String, value: Double)
    case malformedTaxFigure(state: String, value: String)
}

/// Pure, deterministic payload validation — no I/O, fully unit-testable.
enum StateDataValidator {

    static let supportedSchemaVersion = 1
    /// Sanity bounds: no US state minimum wage is plausibly outside this
    /// range for the supported lifetime of this schema version.
    static let minimumWageBounds = 5.0...40.0
    static let maxTaxFigureLength = 120

    /// Characters permitted in tax-rate display strings. These strings are
    /// interpolated into the AI coach's system prompt, so the boundary is
    /// deliberately tight — no newlines, no markup, no exotic punctuation.
    private static let allowedTaxFigureCharacters: CharacterSet = {
        var set = CharacterSet.alphanumerics
        set.insert(charactersIn: " %$().,'!+-/&")
        return set
    }()

    /// Parses the human-readable vintage stamp ("June 2026") shared by the
    /// compiled tables and override payloads. en_US_POSIX + UTC so the
    /// comparison is deterministic regardless of device locale.
    static func date(fromVerifiedAsOf stamp: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.dateFormat = "MMMM yyyy"
        return formatter.date(from: stamp)
    }

    /// Throws on the first violation. A payload either passes in full or is
    /// discarded in full — there is no partial application.
    static func validate(
        _ payload: StateDataOverridePayload,
        compiledVerifiedAsOf: String = StatePFLData.verifiedAsOf
    ) throws {
        guard payload.schemaVersion == supportedSchemaVersion else {
            throw StateDataValidationError.unsupportedSchemaVersion(payload.schemaVersion)
        }
        guard let payloadDate = date(fromVerifiedAsOf: payload.verifiedAsOf) else {
            throw StateDataValidationError.unparseableVerifiedAsOf(payload.verifiedAsOf)
        }
        guard let compiledDate = date(fromVerifiedAsOf: compiledVerifiedAsOf) else {
            // Defensive: if the compiled stamp ever becomes unparseable we
            // cannot prove the payload is newer, so we reject the override.
            throw StateDataValidationError.unparseableVerifiedAsOf(compiledVerifiedAsOf)
        }
        guard payloadDate >= compiledDate else {
            throw StateDataValidationError.staleVerifiedAsOf(
                payload: payload.verifiedAsOf, compiled: compiledVerifiedAsOf
            )
        }
        guard !payload.states.isEmpty else {
            throw StateDataValidationError.emptyStates
        }
        for (key, figures) in payload.states {
            guard USState(rawValue: key) != nil else {
                throw StateDataValidationError.unknownState(key)
            }
            if let wage = figures.minimumWage {
                guard minimumWageBounds.contains(wage) else {
                    throw StateDataValidationError.minimumWageOutOfBounds(state: key, value: wage)
                }
            }
            for figure in [figures.stateIncomeTaxRate, figures.salesTaxRate].compactMap({ $0 }) {
                try validateTaxFigure(figure, state: key)
            }
        }
    }

    private static func validateTaxFigure(_ value: String, state: String) throws {
        let trimmed = value.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty,
              trimmed.count <= maxTaxFigureLength,
              trimmed.unicodeScalars.allSatisfy({ allowedTaxFigureCharacters.contains($0) })
        else {
            throw StateDataValidationError.malformedTaxFigure(state: state, value: value)
        }
    }
}

// MARK: - Snapshot (pure resolution)

/// Immutable resolution table: override value if a validated payload carries
/// one, compiled value otherwise. Pure value type — unit-testable without
/// touching the singleton, disk, or network.
struct StateDataSnapshot: Equatable, Sendable {

    /// A payload that has already passed `StateDataValidator.validate`,
    /// or nil when the compiled tables are authoritative.
    let payload: StateDataOverridePayload?

    func minimumWage(for state: USState) -> Double {
        payload?.states[state.rawValue]?.minimumWage ?? state.minimumWage
    }

    func stateIncomeTaxRate(for state: USState) -> String {
        payload?.states[state.rawValue]?.stateIncomeTaxRate ?? state.stateIncomeTaxRate
    }

    func salesTaxRate(for state: USState) -> String {
        payload?.states[state.rawValue]?.salesTaxRate ?? state.salesTaxRate
    }

    /// The vintage stamp the coach prompt hedges with — server-injected when
    /// an override is live, compiled otherwise.
    var verifiedAsOf: String {
        payload?.verifiedAsOf ?? StatePFLData.verifiedAsOf
    }
}

// MARK: - Remote Engine

/// Owns the override lifecycle: disk-cache load on launch, background
/// refresh, validation, atomic persistence, in-memory swap.
@MainActor
final class StateDataRemote: ObservableObject {

    static let shared = StateDataRemote()

    /// The active resolution table. Starts as compiled-only and is swapped
    /// wholesale (never mutated in place) when a payload validates.
    @Published private(set) var snapshot = StateDataSnapshot(payload: nil)

    /// Convenience for prompt builders.
    var verifiedAsOf: String { snapshot.verifiedAsOf }

    /// Hard cap on accepted payload size — the real payload is ~8 KB.
    private static let maxPayloadBytes = 262_144

    private init() {}

    /// Call once at launch, off the critical path. Loads the cached override
    /// immediately (offline-safe), then refreshes from the network.
    func bootstrap() async {
        loadCachedOverride()
        await refresh()
    }

    // MARK: Disk cache

    private static func cacheFileURL() -> URL? {
        guard let support = FileManager.default.urls(
            for: .applicationSupportDirectory, in: .userDomainMask
        ).first else { return nil }
        return support
            .appendingPathComponent("StateData", isDirectory: true)
            .appendingPathComponent("override-v1.json")
    }

    private func loadCachedOverride() {
        guard let url = Self.cacheFileURL(),
              let data = try? Data(contentsOf: url)
        else { return }
        do {
            let payload = try JSONDecoder().decode(StateDataOverridePayload.self, from: data)
            try StateDataValidator.validate(payload)
            snapshot = StateDataSnapshot(payload: payload)
        } catch {
            // A cached payload that no longer validates (corrupt file, or the
            // compiled baseline advanced past its vintage) is dead weight.
            try? FileManager.default.removeItem(at: url)
        }
    }

    private func persist(_ data: Data) {
        guard let url = Self.cacheFileURL() else { return }
        do {
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(), withIntermediateDirectories: true
            )
            try data.write(to: url, options: .atomic)
        } catch {
            // Persistence failure only costs the next cold launch the cached
            // copy — the in-memory swap below still applies for this session.
            AppConstants.logError(error, context: "StateDataRemote.persist")
        }
    }

    // MARK: Network refresh

    /// Fetches, validates, persists, and swaps in the latest payload.
    /// Every failure mode is silent by design: compiled data remains active.
    func refresh() async {
        let urlString = AppConstants.stateDataOverrideURL
        guard !urlString.isEmpty, let url = URL(string: urlString) else { return }

        var request = URLRequest(url: url)
        request.timeoutInterval = 15

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200,
                  data.count <= Self.maxPayloadBytes
            else { return }

            let payload = try JSONDecoder().decode(StateDataOverridePayload.self, from: data)
            try StateDataValidator.validate(payload)

            guard payload != snapshot.payload else { return } // already active
            persist(data)
            snapshot = StateDataSnapshot(payload: payload)
        } catch {
            #if DEBUG
            print("[StateDataRemote.refresh] override skipped: \(error)")
            #endif
        }
    }
}

// MARK: - Lookup Seam

extension USState {
    /// Minimum wage with any validated remote override applied;
    /// compiled `minimumWage` otherwise.
    @MainActor var liveMinimumWage: Double {
        StateDataRemote.shared.snapshot.minimumWage(for: self)
    }

    /// Income-tax display string with any validated remote override applied;
    /// compiled `stateIncomeTaxRate` otherwise.
    @MainActor var liveStateIncomeTaxRate: String {
        StateDataRemote.shared.snapshot.stateIncomeTaxRate(for: self)
    }

    /// Sales-tax display string with any validated remote override applied;
    /// compiled `salesTaxRate` otherwise.
    @MainActor var liveSalesTaxRate: String {
        StateDataRemote.shared.snapshot.salesTaxRate(for: self)
    }
}
