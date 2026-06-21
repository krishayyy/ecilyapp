//
//  DecisionLibrary+BudgetCity.swift
//  ecily
//
//  Budget City `.decide` configs. bc_01 is the reference build — the golden
//  path the rest of the fleet copies. Remaining bc_* lessons land in Wave 2.
//

import Foundation

func budgetCityDecision(_ lessonID: String, tier: AgeGroup? = nil) -> DecisionConfig? {
    switch lessonID {
    case "bc_01": return bc01_parkTheYear()
    default:      return nil
    }
}

// MARK: - bc_01 "Park the Year" (allocate)
//
// Allocate a year of allowance ($2,080) across four vaults, then RUN THE YEAR.
// Real math erodes idle cash by 3% inflation, grows a 4% HYSA past it, and
// devalues an in-game token. The losable move is parking dollars where they
// quietly lose buying power — "doing nothing with money is a slow leak."
private func bc01_parkTheYear() -> DecisionConfig {
    let total = 2080.0
    let inflation = 0.03

    // Real (inflation-adjusted) value of `amount` after one year in a vault.
    func realValue(_ amount: Double, rate: Double, isToken: Bool) -> Double {
        let nominal = isToken
            ? amount * 0.6                                   // mid-year patch cuts its value
            : amount * pow(1 + rate / 12, 12)               // monthly compounding
        return nominal / (1 + inflation)
    }

    // Anchor numbers for the teach line: the SAME $2,080 in two vaults.
    let drawerFull = realValue(total, rate: 0,    isToken: false)   // ~2019
    let hysaFull   = realValue(total, rate: 0.04, isToken: false)   // ~2102

    let buckets = [
        Bucket(id: "drawer",   label: "Cash drawer",        subtitle: "0% — just sits there", rate: 0,     icon: "tray.fill"),
        Bucket(id: "checking", label: "Checking",           subtitle: "0.01% APY",            rate: 0.0001, icon: "creditcard.fill"),
        Bucket(id: "hysa",     label: "High-yield savings",  subtitle: "4% APY",               rate: 0.04,  icon: "building.columns.fill"),
        Bucket(id: "token",    label: "In-game balance",     subtitle: "locked to one game",   rate: 0,     icon: "gamecontroller.fill"),
    ]
    let rateByID = Dictionary(uniqueKeysWithValues: buckets.map { ($0.id, $0.rate) })
    let labelByID = Dictionary(uniqueKeysWithValues: buckets.map { ($0.id, $0.label) })

    return DecisionConfig(
        lessonID: "bc_01",
        archetype: .allocate,
        eyebrow: "PARK THE YEAR",
        predictionPrompt: "Cash sitting in a drawer for a year — what happens to what it can BUY?",
        predictionOptions: ["It buys more", "It buys the same", "It buys less"],
        predictionAnswerIndex: 2,
        choiceSpace: .allocate(buckets, total: total),
        actionPrompt: "You'll get $2,080 this year ($40/week). Put every dollar somewhere — then run the year.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: total, actual: total,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "High-yield savings",
                                       prompt: "Park the year")
            }
            var totalReal = 0.0
            for (id, amount) in split {
                let isToken = (id == "token")
                totalReal += realValue(amount, rate: rateByID[id] ?? 0, isToken: isToken)
            }
            let dominant = split.max(by: { $0.value < $1.value })?.key ?? "drawer"
            let keptValue = totalReal >= total - 0.5            // kept buying power?
            let lost = total - totalReal
            return DecisionOutcome(
                met: keptValue,
                predicted: total,
                actual: totalReal,
                feltCost: abs(lost),
                feltCostString: keptValue
                    ? "Your $2,080 still buys like \(EcilyFormat.currency(totalReal)) — you beat inflation."
                    : "Inflation quietly ate \(EcilyFormat.currency(lost)). Your $2,080 now buys like \(EcilyFormat.currency(totalReal)).",
                choiceLabel: "mostly \(labelByID[dominant] ?? "the drawer")",
                bestLabel: "High-yield savings",
                prompt: "Cash in a drawer for a year — buys more, same, or less?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Same $2,080: stuffed in the drawer it can only buy about \(EcilyFormat.currency(drawerFull)) of stuff a year later — in a 4% account it's \(EcilyFormat.currency(hysaFull)). Idle cash isn't safe. It's a slow leak."
        },
        honestyNote: "Modeled at 3% inflation — real rates move year to year."
    )
}
