//
//  SpendingStore.swift
//  ecily
//
//  Pro-grade budgeting: income tracking, per-category percent allocations,
//  50/30/20 preset support, transaction logging. Modeled on YNAB / Copilot / Monarch.
//

import Foundation
import SwiftUI
import Combine
import Security

extension Notification.Name {
    static let ecilySpendingLogged = Notification.Name("ecilySpendingLogged")
}

// MARK: - Keychain Store
//
// A minimal Keychain-backed key/value store for SENSITIVE financial figures
// (a minor's income, budget, individual spending amounts, savings goal balances,
// and per-category dollar limits). Previously these landed in plaintext
// UserDefaults, which is trivially readable from an unencrypted device backup
// or a jailbroken/file-access scenario. The Keychain encrypts items at rest and
// is far harder to exfiltrate.
//
// Notes:
// - We use `kSecClassGenericPassword` with a fixed service string and per-value
//   account keys (mirroring the old UserDefaults keys, so call sites/behavior
//   are preserved).
// - Accessibility is `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`:
//   readable in the background after first unlock (needed since the store loads
//   at launch) and never migrated to a new device via backup — appropriate for
//   a minor's private financial data.
// - No new dependencies; only the system `Security` framework.
//
// Residual risk: this protects data AT REST on the device. It does not encrypt
// data in memory or guard against a fully compromised (root) process. Migration
// from any pre-existing plaintext UserDefaults values is handled transparently
// in `SpendingStore.load()`, after which the plaintext copies are deleted.
enum KeychainStore {
    private static let service = "com.ecily.spendingstore.secure"

    @discardableResult
    static func setData(_ data: Data, for account: String) -> Bool {
        let baseQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        // Try update first; if nothing exists, add.
        let attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        let updateStatus = SecItemUpdate(baseQuery as CFDictionary, attributes as CFDictionary)
        if updateStatus == errSecSuccess { return true }
        if updateStatus == errSecItemNotFound {
            var addQuery = baseQuery
            addQuery[kSecValueData as String] = data
            addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            return SecItemAdd(addQuery as CFDictionary, nil) == errSecSuccess
        }
        return false
    }

    static func data(for account: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess else { return nil }
        return result as? Data
    }

    @discardableResult
    static func remove(_ account: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }

    // Convenience for scalar Doubles (income, budget).
    @discardableResult
    static func setDouble(_ value: Double, for account: String) -> Bool {
        var v = value
        let data = Data(bytes: &v, count: MemoryLayout<Double>.size)
        return setData(data, for: account)
    }

    static func double(for account: String) -> Double? {
        guard let data = data(for: account), data.count == MemoryLayout<Double>.size else { return nil }
        return data.withUnsafeBytes { $0.loadUnaligned(as: Double.self) }
    }
}

// MARK: - Category

enum SpendingCategory: String, CaseIterable, Codable {
    case food, transport, shopping, fun, bills, savings, other
    case selfCare, education, health, subscriptions, giving

    var label: String {
        switch self {
        case .food:          return "Food"
        case .transport:     return "Transit"
        case .shopping:      return "Shopping"
        case .fun:           return "Fun"
        case .bills:         return "Bills"
        case .savings:       return "Savings"
        case .other:         return "Other"
        case .selfCare:      return "Self Care"
        case .education:     return "Education"
        case .health:        return "Health"
        case .subscriptions: return "Subscriptions"
        case .giving:        return "Giving"
        }
    }

    var icon: String {
        switch self {
        case .food:          return "fork.knife"
        case .transport:     return "car.fill"
        case .shopping:      return "bag.fill"
        case .fun:           return "gamecontroller.fill"
        case .bills:         return "bolt.fill"
        case .savings:       return "banknote.fill"
        case .other:         return "ellipsis.circle.fill"
        case .selfCare:      return "sparkles"
        case .education:     return "book.fill"
        case .health:        return "heart.fill"
        case .subscriptions: return "app.badge.fill"
        case .giving:        return "gift.fill"
        }
    }

    var color: Color {
        switch self {
        case .food:          return EcilyDesign.Colors.jobOrange
        case .transport:     return EcilyDesign.Colors.taxBlue
        case .shopping:      return EcilyDesign.Colors.creditPink
        case .fun:           return EcilyDesign.Colors.periwinkle
        case .bills:         return EcilyDesign.Colors.warning
        case .savings:       return EcilyDesign.Colors.wallStreetGreen
        case .other:         return EcilyDesign.Colors.realEstateBrown
        case .selfCare:      return Color(hex: "#E8A0BF")
        case .education:     return Color(hex: "#7BAFD4")
        case .health:        return Color(hex: "#D47B7B")
        case .subscriptions: return Color(hex: "#9B8BD4")
        case .giving:        return Color(hex: "#D4A96A")
        }
    }

    /// Maps each category to its 50/30/20 bucket
    var rule503020Bucket: BudgetBucket {
        switch self {
        case .bills, .transport, .food, .health, .education: return .needs
        case .shopping, .fun, .other, .selfCare, .subscriptions, .giving: return .wants
        case .savings: return .savings
        }
    }
}

enum BudgetBucket: String, CaseIterable, Codable {
    case needs, wants, savings

    var label: String {
        switch self {
        case .needs:   return "Needs"
        case .wants:   return "Wants"
        case .savings: return "Savings"
        }
    }

    var defaultPercent: Double {
        switch self {
        case .needs:   return 0.50
        case .wants:   return 0.30
        case .savings: return 0.20
        }
    }

    var color: Color {
        switch self {
        case .needs:   return EcilyDesign.Colors.taxBlue  // blue — essentials
        case .wants:   return EcilyDesign.Colors.creditPink  // pink — fun
        case .savings: return EcilyDesign.Colors.wallStreetGreen  // green — future
        }
    }

    var icon: String {
        switch self {
        case .needs:   return "house.fill"
        case .wants:   return "sparkles"
        case .savings: return "chart.line.uptrend.xyaxis"
        }
    }

    var description: String {
        switch self {
        case .needs:   return "Rent, food, transport, bills"
        case .wants:   return "Shopping, fun, entertainment"
        case .savings: return "Future you — investments, goals"
        }
    }
}

// MARK: - Entry

struct SpendingEntry: Identifiable, Codable {
    var id: String = UUID().uuidString
    var amount: Double
    var category: SpendingCategory
    var note: String
    var date: Date
}

// MARK: - Savings Goal

struct SavingsGoal: Identifiable, Codable {
    var id: String = UUID().uuidString
    var name: String
    var emoji: String
    var targetAmount: Double
    var savedAmount: Double = 0
    var deadline: Date? = nil
    var createdAt: Date = Date()
    var completedAt: Date? = nil

    var progress: Double { min(savedAmount / max(targetAmount, 1), 1.0) }
    var remaining: Double { max(targetAmount - savedAmount, 0) }
    var isComplete: Bool { savedAmount >= targetAmount }
    var iconName: String { Self.iconName(forLegacyValue: emoji) }

    static func iconName(forLegacyValue value: String) -> String {
        switch value {
        case "🚗": return "car.fill"
        case "✈️": return "airplane"
        case "👟": return "figure.walk"
        case "🎵": return "music.note"
        case "💻": return "laptopcomputer"
        case "📱": return "iphone"
        case "🎸": return "guitars.fill"
        case "🎮": return "gamecontroller.fill"
        case "🏋️": return "dumbbell.fill"
        case "🎓": return "graduationcap.fill"
        case "💍": return "diamond.fill"
        case "📷": return "camera.fill"
        case "🛍️": return "bag.fill"
        case "⌚": return "applewatch"
        case "🏄": return "figure.surfing"
        case "🎬": return "movieclapper.fill"
        case "🍕": return "fork.knife"
        default:
            // New goals store SF Symbol names directly in this field; the
            // emoji cases above remain only as a legacy-decoding fallback.
            if !value.isEmpty, value.unicodeScalars.allSatisfy({ $0.isASCII }) {
                return value
            }
            return "target"
        }
    }

    /// Weekly contribution rate needed to hit deadline
    func weeklyNeeded(from now: Date = Date()) -> Double? {
        guard let dl = deadline, dl > now, remaining > 0 else { return nil }
        let weeks = max(now.distance(to: dl) / (7 * 86400), 1)
        return remaining / weeks
    }

    /// Estimated finish date from the saving pace since the goal was created.
    func projectedFinish(from now: Date = Date()) -> Date? {
        guard savedAmount > 0, remaining > 0 else { return nil }
        let weeksElapsed = max(now.timeIntervalSince(createdAt) / (7 * 86400), 0.5)
        let perWeek = savedAmount / weeksElapsed
        guard perWeek > 0 else { return nil }
        let weeksLeft = remaining / perWeek
        guard weeksLeft.isFinite, weeksLeft < 520 else { return nil }   // cap ~10y
        return Calendar.current.date(byAdding: .day, value: Int((weeksLeft * 7).rounded()), to: now)
    }
}

// MARK: - Budget Framework

enum BudgetFramework: String, CaseIterable, Codable {
    case rule503020
    case rule8020
    case zeroBased
    case teenSplit

    var name: String {
        switch self {
        case .rule503020: return "50/30/20"
        case .rule8020:   return "80/20"
        case .zeroBased:  return "Zero-Based"
        case .teenSplit:  return "Teen Split"
        }
    }

    var tagline: String {
        switch self {
        case .rule503020: return "The classic — balanced and proven"
        case .rule8020:   return "Simple: spend 80, save 20"
        case .zeroBased:  return "Every dollar has a job"
        case .teenSplit:  return "Built for school life"
        }
    }

    var description: String {
        switch self {
        case .rule503020:
            return "Spend 50% on needs (food, transport, bills), 30% on wants (fun, shopping), and save 20%. Used by millions — it just works."
        case .rule8020:
            return "Keep it simple. Set aside 20% the moment income arrives, then spend the remaining 80% freely. Less decisions, same result."
        case .zeroBased:
            return "Assign every dollar a purpose before the month starts. Your budget = $0 leftover. Forces intentionality — favored by serious savers."
        case .teenSplit:
            return "Designed for irregular teen income. 10% giving, 30% saving, 60% spending. Builds habits early without feeling restrictive."
        }
    }

    var needsPct: Double {
        switch self {
        case .rule503020: return 0.50
        case .rule8020:   return 0.60
        case .zeroBased:  return 0.50
        case .teenSplit:  return 0.60
        }
    }

    var wantsPct: Double {
        switch self {
        case .rule503020: return 0.30
        case .rule8020:   return 0.20
        case .zeroBased:  return 0.30
        case .teenSplit:  return 0.30
        }
    }

    var savingsPct: Double {
        switch self {
        case .rule503020: return 0.20
        case .rule8020:   return 0.20
        case .zeroBased:  return 0.20
        case .teenSplit:  return 0.10
        }
    }

    var givingPct: Double {
        switch self {
        case .teenSplit: return 0.10
        default:         return 0.00
        }
    }

    var icon: String {
        switch self {
        case .rule503020: return "chart.pie.fill"
        case .rule8020:   return "arrow.left.arrow.right"
        case .zeroBased:  return "equal.circle.fill"
        case .teenSplit:  return "graduationcap.fill"
        }
    }

    var accentColor: Color {
        switch self {
        case .rule503020: return EcilyDesign.Colors.periwinkle
        case .rule8020:   return EcilyDesign.Colors.wallStreetGreen
        case .zeroBased:  return EcilyDesign.Colors.warning
        case .teenSplit:  return Color(hex: "#D47B7B")
        }
    }
}

// MARK: - Life Stage

enum LifeStage: String, CaseIterable, Codable {
    case school, college, working

    var label: String {
        switch self {
        case .school:  return "In School"
        case .college: return "In College"
        case .working: return "Working"
        }
    }

    var subtitle: String {
        switch self {
        case .school:  return "Allowance, part-time, or chores money"
        case .college: return "Campus life, side hustles, loans"
        case .working: return "Full or part-time income"
        }
    }

    var icon: String {
        switch self {
        case .school:  return "pencil.and.ruler.fill"
        case .college: return "building.columns.fill"
        case .working: return "briefcase.fill"
        }
    }

    /// Suggested default category limits as % of spendable income
    func defaultLimitFractions(for framework: BudgetFramework) -> [SpendingCategory: Double] {
        let spendable = framework.needsPct + framework.wantsPct
        switch self {
        case .school:
            return [
                .food:          spendable * 0.25,
                .fun:           spendable * 0.20,
                .shopping:      spendable * 0.15,
                .transport:     spendable * 0.10,
                .subscriptions: spendable * 0.10,
                .selfCare:      spendable * 0.05,
                .giving:        spendable * 0.05,
                .education:     spendable * 0.10,
            ]
        case .college:
            return [
                .food:          spendable * 0.30,
                .transport:     spendable * 0.15,
                .shopping:      spendable * 0.12,
                .fun:           spendable * 0.15,
                .subscriptions: spendable * 0.08,
                .selfCare:      spendable * 0.05,
                .health:        spendable * 0.05,
                .education:     spendable * 0.10,
            ]
        case .working:
            return [
                .food:          spendable * 0.20,
                .transport:     spendable * 0.15,
                .bills:         spendable * 0.20,
                .shopping:      spendable * 0.12,
                .fun:           spendable * 0.10,
                .subscriptions: spendable * 0.08,
                .selfCare:      spendable * 0.05,
                .health:        spendable * 0.05,
                .giving:        spendable * 0.05,
            ]
        }
    }
}

// MARK: - Store

@MainActor
class SpendingStore: ObservableObject {
    @Published var entries: [SpendingEntry] = []
    @Published var savingsGoals: [SavingsGoal] = []
    @Published var monthlyBudget: Double = 500.0
    @Published var monthlyIncome: Double = 0.0
    @Published var bucketAllocations: [BudgetBucket: Double] = [
        .needs:   0.50,
        .wants:   0.30,
        .savings: 0.20
    ]
    @Published var hasSetupBudget: Bool = false
    @Published var customCategoryNames: [String: String] = [:]
    @Published var categoryLimits: [SpendingCategory: Double] = [:]
    @Published var selectedFramework: BudgetFramework = .rule503020
    @Published var lifeStage: LifeStage = .school

    // Savings automation
    @Published var contributions: [Contribution] = []
    @Published var autoSaveRules: [String: AutoSaveRule] = [:]   // goalID -> rule
    @Published var roundUpEnabled: Bool = false
    @Published var roundUpGoalID: String? = nil

    private let entriesKey      = "ecily_spending_v1"
    private let budgetKey       = "ecily_budget_v1"
    private let incomeKey       = "ecily_income_v1"
    private let allocKey        = "ecily_alloc_v1"
    private let setupKey        = "ecily_budget_setup_v1"
    private let goalsKey        = "ecily_goals_v1"
    private let customNamesKey  = "ecily_custom_cat_names_v1"
    private let limitsKey       = "ecily_cat_limits_v1"
    private let frameworkKey    = "ecily_framework_v1"
    private let lifeStageKey    = "ecily_life_stage_v1"
    private let contributionsKey = "ecily_contributions_v1"
    private let autoSaveKey      = "ecily_autosave_v1"
    private let roundUpKey       = "ecily_roundup_v1"
    private let roundUpGoalKey   = "ecily_roundup_goal_v1"

    init() { load() }

    // MARK: - Mutations

    func add(_ entry: SpendingEntry) {
        entries.insert(entry, at: 0)
        save()
        applyRoundUp(for: entry)
        NotificationCenter.default.post(name: .ecilySpendingLogged, object: nil)
    }

    func delete(id: String) {
        entries.removeAll { $0.id == id }
        save()
    }

    func setBudget(_ amount: Double) {
        monthlyBudget = max(1, amount)
        // Sensitive figure — stored encrypted in the Keychain, not UserDefaults.
        KeychainStore.setDouble(monthlyBudget, for: budgetKey)
    }

    func setIncome(_ amount: Double) {
        monthlyIncome = max(0, amount)
        // Sensitive figure — stored encrypted in the Keychain, not UserDefaults.
        KeychainStore.setDouble(monthlyIncome, for: incomeKey)
        // Sync overall budget = needs + wants (savings is separate goal)
        let spendableShare = (bucketAllocations[.needs] ?? 0) + (bucketAllocations[.wants] ?? 0)
        let derived = monthlyIncome * spendableShare
        if derived > 0 { setBudget(derived) }
    }

    func setAllocations(needs: Double, wants: Double, savings: Double) {
        // Normalize so they sum to 1.0
        let sum = max(needs + wants + savings, 0.0001)
        bucketAllocations[.needs]   = needs   / sum
        bucketAllocations[.wants]   = wants   / sum
        bucketAllocations[.savings] = savings / sum
        saveAllocations()
        // Recalculate spendable budget
        if monthlyIncome > 0 {
            let spendableShare = (bucketAllocations[.needs] ?? 0) + (bucketAllocations[.wants] ?? 0)
            setBudget(monthlyIncome * spendableShare)
        }
    }

    func apply503020Preset() {
        setAllocations(needs: 0.50, wants: 0.30, savings: 0.20)
    }

    func apply703020Preset() {
        // Aggressive saver: 70% needs, 0% wants, 30% savings
        setAllocations(needs: 0.70, wants: 0.00, savings: 0.30)
    }

    func apply603010Preset() {
        // Lean version — high savers
        setAllocations(needs: 0.60, wants: 0.10, savings: 0.30)
    }

    func markSetupComplete() {
        hasSetupBudget = true
        UserDefaults.standard.set(true, forKey: setupKey)
    }

    func resetSetup() {
        hasSetupBudget = false
        UserDefaults.standard.set(false, forKey: setupKey)
    }

    // MARK: - Framework & Life Stage

    func applyFramework(_ framework: BudgetFramework, lifeStage stage: LifeStage) {
        selectedFramework = framework
        lifeStage = stage
        setAllocations(needs: framework.needsPct, wants: framework.wantsPct, savings: framework.savingsPct)
        let fractions = stage.defaultLimitFractions(for: framework)
        for (cat, frac) in fractions {
            categoryLimits[cat] = max(monthlyIncome * frac, 1)
        }
        saveLimits()
        UserDefaults.standard.set(framework.rawValue, forKey: frameworkKey)
        UserDefaults.standard.set(stage.rawValue, forKey: lifeStageKey)
    }

    func setCategoryLimit(_ cat: SpendingCategory, limit: Double) {
        categoryLimits[cat] = max(0, limit)
        saveLimits()
    }

    func removeCategoryLimit(_ cat: SpendingCategory) {
        categoryLimits.removeValue(forKey: cat)
        saveLimits()
    }

    // MARK: - Per-category computed helpers

    func categorySpent(_ cat: SpendingCategory) -> Double {
        thisMonthEntries.filter { $0.category == cat }.reduce(0) { $0 + $1.amount }
    }

    func categoryRemaining(_ cat: SpendingCategory) -> Double {
        guard let limit = categoryLimits[cat] else { return 0 }
        return max(limit - categorySpent(cat), 0)
    }

    func categoryFraction(_ cat: SpendingCategory) -> Double {
        guard let limit = categoryLimits[cat], limit > 0 else { return 0 }
        return min(categorySpent(cat) / limit, 1.0)
    }

    /// Categories that have a budget limit set, sorted by fraction spent desc
    var categoriesWithLimits: [(SpendingCategory, Double)] {
        categoryLimits.keys.sorted {
            categoryFraction($0) > categoryFraction($1)
        }.map { ($0, categoryLimits[$0]!) }
    }

    /// True if any category is over its limit
    var hasOverBudgetCategory: Bool {
        categoryLimits.keys.contains { categoryFraction($0) >= 1.0 }
    }

    /// Total budgeted spend across all category limits
    var totalCategoryBudget: Double {
        categoryLimits.values.reduce(0, +)
    }

    /// Total remaining across all limited categories
    var totalCategoryRemaining: Double {
        categoryLimits.keys.reduce(0) { $0 + categoryRemaining($1) }
    }

    // MARK: - Custom Category Names

    /// Returns the user-set label if one exists, otherwise the default enum label.
    func categoryLabel(_ cat: SpendingCategory) -> String {
        customCategoryNames[cat.rawValue] ?? cat.label
    }

    /// Set a custom name for a category. Pass empty string to reset to default.
    func renameCategory(_ cat: SpendingCategory, to name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty {
            customCategoryNames.removeValue(forKey: cat.rawValue)
        } else {
            customCategoryNames[cat.rawValue] = trimmed
        }
        saveCustomNames()
    }

    // MARK: - Savings Goal Mutations

    func addGoal(_ goal: SavingsGoal) {
        savingsGoals.insert(goal, at: 0)
        saveGoals()
    }

    func contribute(to id: String, amount: Double, source: ContributionSource = .manual) {
        guard amount > 0, let i = savingsGoals.firstIndex(where: { $0.id == id }) else { return }
        savingsGoals[i].savedAmount += amount
        if savingsGoals[i].isComplete && savingsGoals[i].completedAt == nil {
            savingsGoals[i].completedAt = Date()
        }
        contributions.insert(Contribution(goalID: id, amount: amount, source: source), at: 0)
        saveGoals()
        saveContributions()
    }

    // MARK: - Savings Automation

    /// Recent contributions for one goal, newest first.
    func activity(for goalID: String, limit: Int = 8) -> [Contribution] {
        contributions.filter { $0.goalID == goalID }
            .sorted { $0.date > $1.date }
            .prefix(limit)
            .map { $0 }
    }

    func autoSaveRule(for goalID: String) -> AutoSaveRule? { autoSaveRules[goalID] }

    func setAutoSave(goalID: String, amount: Double, cadence: SaveCadence) {
        let next = autoSaveRules[goalID]?.nextRun ?? cadence.next(after: Date())
        autoSaveRules[goalID] = AutoSaveRule(amount: max(1, amount), cadence: cadence, nextRun: next)
        saveAutoSave()
    }

    func clearAutoSave(goalID: String) {
        autoSaveRules.removeValue(forKey: goalID)
        saveAutoSave()
    }

    func setRoundUp(enabled: Bool, goalID: String? = nil) {
        roundUpEnabled = enabled
        if let goalID { roundUpGoalID = goalID }
        if roundUpGoalID == nil {
            roundUpGoalID = savingsGoals.first(where: { !$0.isComplete })?.id
        }
        saveRoundUpPrefs()
    }

    /// Applies any auto-save rules whose next-run date has passed (catches up missed periods).
    func processDueAutoSaves(now: Date = Date()) {
        var changed = false
        for (goalID, var rule) in autoSaveRules {
            guard savingsGoals.contains(where: { $0.id == goalID }) else {
                autoSaveRules.removeValue(forKey: goalID); changed = true; continue
            }
            var guardCount = 0
            while rule.nextRun <= now && guardCount < 60 {
                if savingsGoals.first(where: { $0.id == goalID })?.isComplete == true { break }
                contribute(to: goalID, amount: rule.amount, source: .auto)
                rule.nextRun = rule.cadence.next(after: rule.nextRun)
                guardCount += 1
                changed = true
            }
            autoSaveRules[goalID] = rule
        }
        if changed { saveAutoSave() }
    }

    /// Banks the spare change from a purchase into the round-up goal.
    private func applyRoundUp(for entry: SpendingEntry) {
        guard roundUpEnabled, let gid = roundUpGoalID,
              let goal = savingsGoals.first(where: { $0.id == gid }), !goal.isComplete else { return }
        let change = entry.amount.rounded(.up) - entry.amount
        let toSave = change > 0.005 ? change : 1.0   // whole-dollar buys still bank $1
        contribute(to: gid, amount: toSave, source: .roundUp)
    }

    func deleteGoal(id: String) {
        savingsGoals.removeAll { $0.id == id }
        saveGoals()
    }

    func reorderGoals(from source: IndexSet, to destination: Int) {
        savingsGoals.move(fromOffsets: source, toOffset: destination)
        saveGoals()
    }

    // MARK: - Computed: weekly totals

    var thisWeekEntries: [SpendingEntry] {
        let cal = Calendar.current
        let now = Date()
        return entries.filter { cal.isDate($0.date, equalTo: now, toGranularity: .weekOfYear) }
    }

    var thisWeekTotal: Double { thisWeekEntries.reduce(0) { $0 + $1.amount } }

    var weeklyBudget: Double {
        // If income is set use that, otherwise fall back to monthly / 4
        let income = monthlyIncome > 0 ? monthlyIncome : monthlyBudget
        let spendable = (bucketAllocations[.needs] ?? 0.5) + (bucketAllocations[.wants] ?? 0.3)
        return (income * spendable) / 4.33
    }

    var weeklyFraction: Double { min(thisWeekTotal / max(weeklyBudget, 1), 1.0) }

    // MARK: - Computed: monthly totals

    var thisMonthEntries: [SpendingEntry] {
        let cal = Calendar.current
        let now = Date()
        return entries.filter { cal.isDate($0.date, equalTo: now, toGranularity: .month) }
    }

    var thisMonthTotal: Double { thisMonthEntries.reduce(0) { $0 + $1.amount } }

    var budgetFraction: Double { min(thisMonthTotal / max(monthlyBudget, 1), 1.0) }

    /// Budget headroom left this month (≥ 0) — "found money" to nudge toward goals.
    var unspentThisMonth: Double { max(monthlyBudget - thisMonthTotal, 0) }

    var categoryTotals: [(SpendingCategory, Double)] {
        let groups = Dictionary(grouping: thisMonthEntries, by: \.category)
        return SpendingCategory.allCases.compactMap { cat in
            let t = groups[cat]?.reduce(0) { $0 + $1.amount } ?? 0
            return t > 0 ? (cat, t) : nil
        }.sorted { $0.1 > $1.1 }
    }

    // MARK: - Computed: bucket math (50/30/20 style)

    func bucketBudget(_ bucket: BudgetBucket) -> Double {
        monthlyIncome * (bucketAllocations[bucket] ?? bucket.defaultPercent)
    }

    func bucketSpent(_ bucket: BudgetBucket) -> Double {
        thisMonthEntries
            .filter { $0.category.rule503020Bucket == bucket }
            .reduce(0) { $0 + $1.amount }
    }

    func bucketRemaining(_ bucket: BudgetBucket) -> Double {
        bucketBudget(bucket) - bucketSpent(bucket)
    }

    func bucketFraction(_ bucket: BudgetBucket) -> Double {
        let b = bucketBudget(bucket)
        guard b > 0 else { return 0 }
        return min(bucketSpent(bucket) / b, 1.0)
    }

    /// Total income - total spending this month. Positive = surplus, negative = deficit.
    var netCashFlow: Double {
        monthlyIncome - thisMonthTotal
    }

    var savingsRate: Double {
        guard monthlyIncome > 0 else { return 0 }
        return max(0, netCashFlow / monthlyIncome)
    }

    /// Smart status string per bucket
    func bucketStatus(_ bucket: BudgetBucket) -> String {
        let remaining = bucketRemaining(bucket)
        if remaining < 0 { return "Over by \(EcilyFormat.currency(abs(remaining)))" }
        return "\(EcilyFormat.currency(remaining)) left"
    }

    // MARK: - Persistence

    private func save() {
        // Spending entries embed dollar amounts — sensitive, Keychain-backed.
        if let data = try? JSONEncoder().encode(entries) {
            KeychainStore.setData(data, for: entriesKey)
        }
    }

    private func saveGoals() {
        // Savings goals embed target/saved dollar balances — sensitive, Keychain-backed.
        if let data = try? JSONEncoder().encode(savingsGoals) {
            KeychainStore.setData(data, for: goalsKey)
        }
    }

    private func saveCustomNames() {
        if let data = try? JSONEncoder().encode(customCategoryNames) {
            UserDefaults.standard.set(data, forKey: customNamesKey)
        }
    }

    private func saveLimits() {
        // Per-category dollar limits — sensitive, Keychain-backed.
        let dict: [String: Double] = Dictionary(uniqueKeysWithValues:
            categoryLimits.map { ($0.key.rawValue, $0.value) })
        if let data = try? JSONEncoder().encode(dict) {
            KeychainStore.setData(data, for: limitsKey)
        }
    }

    private func saveAllocations() {
        let dict: [String: Double] = Dictionary(uniqueKeysWithValues:
            bucketAllocations.map { ($0.key.rawValue, $0.value) })
        if let data = try? JSONEncoder().encode(dict) {
            UserDefaults.standard.set(data, forKey: allocKey)
        }
    }

    private func saveContributions() {
        // Contributions embed dollar amounts — sensitive, Keychain-backed.
        if let data = try? JSONEncoder().encode(contributions) {
            KeychainStore.setData(data, for: contributionsKey)
        }
    }

    private func saveAutoSave() {
        // Auto-save rules embed dollar amounts — sensitive, Keychain-backed.
        if let data = try? JSONEncoder().encode(autoSaveRules) {
            KeychainStore.setData(data, for: autoSaveKey)
        }
    }

    private func saveRoundUpPrefs() {
        UserDefaults.standard.set(roundUpEnabled, forKey: roundUpKey)
        UserDefaults.standard.set(roundUpGoalID, forKey: roundUpGoalKey)
    }

    private func load() {
        // --- Sensitive values: Keychain first, with one-time migration from any
        //     legacy plaintext UserDefaults copies. After migrating, the plaintext
        //     copies are removed so the figures no longer sit unencrypted at rest.

        // Spending entries (embed amounts)
        if let data = KeychainStore.data(for: entriesKey),
           let decoded = try? JSONDecoder().decode([SpendingEntry].self, from: data) {
            entries = decoded
        } else if let data = UserDefaults.standard.data(forKey: entriesKey),
                  let decoded = try? JSONDecoder().decode([SpendingEntry].self, from: data) {
            entries = decoded
            KeychainStore.setData(data, for: entriesKey)
            UserDefaults.standard.removeObject(forKey: entriesKey)
        }

        // Monthly budget
        if let kcBudget = KeychainStore.double(for: budgetKey), kcBudget > 0 {
            monthlyBudget = kcBudget
        } else {
            let savedBudget = UserDefaults.standard.double(forKey: budgetKey)
            if savedBudget > 0 {
                monthlyBudget = savedBudget
                KeychainStore.setDouble(savedBudget, for: budgetKey)
                UserDefaults.standard.removeObject(forKey: budgetKey)
            }
        }

        // Monthly income
        if let kcIncome = KeychainStore.double(for: incomeKey), kcIncome > 0 {
            monthlyIncome = kcIncome
        } else {
            let savedIncome = UserDefaults.standard.double(forKey: incomeKey)
            if savedIncome > 0 {
                monthlyIncome = savedIncome
                KeychainStore.setDouble(savedIncome, for: incomeKey)
                UserDefaults.standard.removeObject(forKey: incomeKey)
            }
        }

        // --- Non-sensitive UI/preference values stay in UserDefaults ---
        if let data = UserDefaults.standard.data(forKey: allocKey),
           let dict = try? JSONDecoder().decode([String: Double].self, from: data) {
            for (key, val) in dict {
                if let bucket = BudgetBucket(rawValue: key) {
                    bucketAllocations[bucket] = val
                }
            }
        }
        hasSetupBudget = UserDefaults.standard.bool(forKey: setupKey)

        // Savings goals (embed dollar balances) — Keychain-backed, with migration.
        if let data = KeychainStore.data(for: goalsKey),
           let decoded = try? JSONDecoder().decode([SavingsGoal].self, from: data) {
            savingsGoals = decoded
        } else if let data = UserDefaults.standard.data(forKey: goalsKey),
                  let decoded = try? JSONDecoder().decode([SavingsGoal].self, from: data) {
            savingsGoals = decoded
            KeychainStore.setData(data, for: goalsKey)
            UserDefaults.standard.removeObject(forKey: goalsKey)
        }

        // Custom category names — non-sensitive, UserDefaults.
        if let data = UserDefaults.standard.data(forKey: customNamesKey),
           let dict = try? JSONDecoder().decode([String: String].self, from: data) {
            customCategoryNames = dict
        }

        // Per-category dollar limits — Keychain-backed, with migration.
        var limitsData = KeychainStore.data(for: limitsKey)
        if limitsData == nil, let legacy = UserDefaults.standard.data(forKey: limitsKey) {
            limitsData = legacy
            KeychainStore.setData(legacy, for: limitsKey)
            UserDefaults.standard.removeObject(forKey: limitsKey)
        }
        if let data = limitsData,
           let dict = try? JSONDecoder().decode([String: Double].self, from: data) {
            for (key, val) in dict {
                if let cat = SpendingCategory(rawValue: key) {
                    categoryLimits[cat] = val
                }
            }
        }
        if let raw = UserDefaults.standard.string(forKey: frameworkKey),
           let fw = BudgetFramework(rawValue: raw) {
            selectedFramework = fw
        }
        if let raw = UserDefaults.standard.string(forKey: lifeStageKey),
           let ls = LifeStage(rawValue: raw) {
            lifeStage = ls
        }

        // Savings automation (new keys — absent on older installs, default to empty).
        if let data = KeychainStore.data(for: contributionsKey),
           let decoded = try? JSONDecoder().decode([Contribution].self, from: data) {
            contributions = decoded
        }
        if let data = KeychainStore.data(for: autoSaveKey),
           let decoded = try? JSONDecoder().decode([String: AutoSaveRule].self, from: data) {
            autoSaveRules = decoded
        }
        roundUpEnabled = UserDefaults.standard.bool(forKey: roundUpKey)
        roundUpGoalID = UserDefaults.standard.string(forKey: roundUpGoalKey)

        // Apply any auto-saves that came due while the app was closed.
        processDueAutoSaves()
    }
}
