//
//  SaveAutomation.swift
//  ecily
//
//  Real savings-app mechanics: recurring auto-save rules, round-ups, and a
//  contribution ledger. Stored alongside (not inside) SavingsGoal so existing
//  saved goals keep decoding cleanly — new keys simply default to empty.
//

import Foundation

// MARK: - Cadence

enum SaveCadence: String, Codable, CaseIterable {
    case weekly, biweekly, monthly

    var label: String {
        switch self {
        case .weekly:   return "Weekly"
        case .biweekly: return "Every 2 weeks"
        case .monthly:  return "Monthly"
        }
    }

    var shortLabel: String {
        switch self {
        case .weekly:   return "week"
        case .biweekly: return "2 weeks"
        case .monthly:  return "month"
        }
    }

    func next(after date: Date) -> Date {
        let cal = Calendar.current
        switch self {
        case .weekly:   return cal.date(byAdding: .day, value: 7, to: date) ?? date
        case .biweekly: return cal.date(byAdding: .day, value: 14, to: date) ?? date
        case .monthly:  return cal.date(byAdding: .month, value: 1, to: date) ?? date
        }
    }
}

// MARK: - Auto-save rule

struct AutoSaveRule: Codable {
    var amount: Double
    var cadence: SaveCadence
    var nextRun: Date
}

// MARK: - Contribution ledger

enum ContributionSource: String, Codable {
    case manual, auto, roundUp, foundMoney

    var label: String {
        switch self {
        case .manual:     return "Added"
        case .auto:       return "Auto-save"
        case .roundUp:    return "Round-up"
        case .foundMoney: return "Found money"
        }
    }

    var icon: String {
        switch self {
        case .manual:     return "plus.circle.fill"
        case .auto:       return "arrow.triangle.2.circlepath"
        case .roundUp:    return "centsign.circle.fill"
        case .foundMoney: return "sparkles"
        }
    }
}

struct Contribution: Identifiable, Codable {
    var id: String = UUID().uuidString
    var goalID: String
    var amount: Double
    var date: Date = Date()
    var source: ContributionSource = .manual
}
