//
//  CreditScoreModel.swift
//  ecily
//
//  ONE shared credit-score model so every credit canvas agrees. Before this,
//  cc_02 (Control Board), cc_03 (Utilization Dial), and the Explore credit arc
//  each rolled their own math, so the same utilization showed three different
//  scores. This is the single source of truth.
//
//  FICO-style and deterministic: a teaching gauge, labeled as modeled in the
//  UI, but the direction and the zone boundaries are the real rule of thumb.
//  Base 850, utilization is the heaviest single lever (~30% of the score),
//  payment history bruises hard, account age slowly lifts. Clamped to the real
//  FICO band of 300 to 850.
//

import Foundation

enum CreditScoreModel {

    /// The real FICO band the score lives in.
    static let band: ClosedRange<Double> = 300...850

    /// Top of the band, the score a thin-but-clean file sits near.
    static let base: Double = 850

    /// Utilization is the single heaviest lever a teen controls month to month.
    /// 0 penalty at or below 10% (the optimal zone), then linear to the full
    /// weight at a maxed-out card. 200 points of a 550-point band keeps it the
    /// ~30% factor FICO describes, and lands a maxed card in the "damage" zone.
    static let utilizationWeight: Double = 200

    /// Each missed payment is brutal: payment history is 35% of the score.
    static let missedPaymentPenalty: Double = 95
    static let maxMissedPayments: Int = 2

    /// Account age is a slow tailwind: nothing new, a small lift with years.
    static let ageBonusAtMax: Double = 40
    static let ageYearsForMaxBonus: Double = 8

    /// The utilization penalty alone, exposed so a canvas can itemize factors.
    /// `utilization` is the ratio of balance to limit, 0 to 1.
    static func utilizationPenalty(forUtilization utilization: Double) -> Double {
        let u = min(max(utilization, 0), 1)
        guard u > 0.10 else { return 0 }
        return (u - 0.10) / 0.90 * utilizationWeight
    }

    /// Full score from every factor. Canvases that model more than utilization
    /// (the Control Board) call this; pass 0 / 0 for a utilization-only gauge.
    static func score(forUtilization utilization: Double,
                      missedPayments: Int = 0,
                      ageYears: Double = 0) -> Double {
        let missedPenalty = Double(min(max(missedPayments, 0), maxMissedPayments))
            * missedPaymentPenalty
        let ageBonus = min(max(ageYears, 0), ageYearsForMaxBonus)
            / ageYearsForMaxBonus * ageBonusAtMax
        let raw = base
            - utilizationPenalty(forUtilization: utilization)
            - missedPenalty
            + ageBonus
        return min(max(raw, band.lowerBound), band.upperBound)
    }
}
