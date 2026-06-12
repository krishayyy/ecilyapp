//
//  StatePFLData.swift
//  ecily
//
//  Personal Finance Literacy (PFL) curriculum data for all 50 US states.
//  Sources: NGPF State of Financial Education dashboard (June 2026), CEE
//  Survey of the States, Jump$tart Coalition, NCSL, Tax Foundation 2026
//  state income tax tables, US DOL and state labor department wage pages,
//  AFNCE/Council for Economic Education, and individual state statutes.
//  Teen labor law data sourced from US DOL FLSA and state labor agency
//  regulations. All wage, tax, and benefit figures below were last
//  verified as of StatePFLData.verifiedAsOf (June 2026). Indexed figures
//  (minimum wages, estate-tax thresholds, 529 caps) change annually —
//  prefer the hedged phrasing already baked into each fact string.
//
//  NOTE: Education mandates change frequently. States marked with
//  "// VERIFY" have requirements confirmed from legislative records
//  but should be re-checked against current state DOE guidance annually.
//  Jump$tart alignment noted where states explicitly reference Jump$tart
//  National Standards in K-12 Personal Finance Education (2021 edition).
//

import Foundation

// MARK: - Verification Metadata

/// Namespace for metadata about the 50-state fact layer.
enum StatePFLData {
    /// The date the state-by-state figures in this file were last verified.
    /// Injected into the AI coach's system prompt so the model hedges
    /// ("as of June 2026") instead of presenting stale numbers as current.
    static let verifiedAsOf = "June 2026"
}

// MARK: - PFL Data Model

struct StatePFLProfile {
    /// Whether standalone personal finance is a graduation requirement
    let pflMandatory: Bool
    /// Grade range where PF education is delivered (e.g. "9-12", "K-12")
    let pflGrades: String
    /// Curriculum standards framework the state follows
    let pflFramework: String
    /// Specific topics the state curriculum mandates or strongly emphasizes
    let requiredTopics: [String]
    /// Whether a work permit / employment certificate is required for minors
    let teenWorkPermitRequired: Bool
    /// Minimum age for most non-agricultural employment (federal floor is 14)
    let minWorkAge: Int
    /// Maximum hours on school days for workers under 16
    let schoolDayHoursLimit: Double
    /// Maximum hours per week during the school year for workers under 16
    let weeklyHoursLimitSchoolYear: Double
    /// Important state-specific curriculum or policy context
    let curriculumNotes: String
    /// Top financial facts the AI coach should reference when personalizing lessons
    let aiCoachFacts: [String]
}

// MARK: - USState Extension

extension USState {

    // swiftlint:disable function_body_length
    var pflProfile: StatePFLProfile {
        switch self {

        // ----------------------------------------------------------------
        // ALABAMA
        // ----------------------------------------------------------------
        case .alabama:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (Alabama Course of Study: Financial Literacy)",
                requiredTopics: [
                    "Earning income and paycheck literacy",
                    "Budgeting and spending plans",
                    "Saving and investing",
                    "Credit and debt management",
                    "Insurance and risk management",
                    "Alabama state income tax basics"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Alabama requires every high school student to complete a Career Preparedness course that includes personal finance content — a requirement in place since the class of 2013. Alabama follows AFNCE-aligned standards.",
                aiCoachFacts: [
                    "Alabama has a graduated state income tax with brackets of 2%, 4%, and 5% (the 5% rate kicks in at just $3,000 of taxable income for single filers) — and it's one of the few states that lets you deduct your federal income tax payments.",
                    "Alabama's minimum wage is $7.25 (federal floor) with no state-level increase scheduled.",
                    "Alabama requires work permits for minors under 16; employers keep the permit on file.",
                    "Alabama has a 4% state sales tax plus local levies that can push total to 10%+.",
                    "Alabama allows minors 16-17 to work longer hours but prohibits hazardous occupations.",
                    "No state-level child labor permit is required for workers 16 and older in Alabama.",
                    "Alabama's constitution prohibits public school districts from raising property taxes above historical caps without local referendum.",
                    "Alabama has a state Section 529 plan (CollegeCounts) with a state tax deduction up to $5,000/year.",
                    "Teens in Alabama can open custodial savings accounts (UTMA) with a parent/guardian as custodian.",
                    "Alabama cut its state sales tax on groceries from 4% to 3% in 2023 and to 2% in 2025 — though local grocery taxes still apply on top."
                ]
            )

        // ----------------------------------------------------------------
        // ALASKA
        // ----------------------------------------------------------------
        case .alaska:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (recommended, not mandated)",
                requiredTopics: [
                    "Budgeting",
                    "Saving",
                    "Career and income planning",
                    "Alaska Permanent Fund Dividend (PFD)"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Alaska has no statewide mandate for standalone personal finance education. Districts may include it within economics or social studies. The Alaska Permanent Fund Dividend is a uniquely important financial concept for all Alaskan teens. No state income tax makes Alaska unusual.",
                aiCoachFacts: [
                    "Alaska has NO state income tax AND no state sales tax — residents keep more of every paycheck.",
                    "Alaska pays eligible residents an annual Permanent Fund Dividend (PFD) — recent dividends have ranged roughly $1,000-$1,700 per person, including teens.",
                    "Alaska's minimum wage is $13.00/hr (since July 2025), rising to $14.00 in July 2026 and $15.00 in July 2027 under Ballot Measure 1.",
                    "No work permit is required in Alaska, but federal FLSA rules still apply to workers under 16.",
                    "Alaska has no statewide sales tax, but many municipalities levy local sales taxes (Juneau: 5%).",
                    "Alaska's cost of living is among the highest in the nation — especially groceries and energy.",
                    "Teens in Alaska can earn PFD dividends from birth by applying annually before March 31.",
                    "Alaska has strong fishing, oil, and tourism industries that hire teens seasonally.",
                    "Custodial (UTMA) accounts are fully available in Alaska for teen savings.",
                    "Alaska's 529 plan (University of Alaska College Savings Plan) has no state tax deduction benefit since there's no state income tax."
                ]
            )

        // ----------------------------------------------------------------
        // ARIZONA
        // ----------------------------------------------------------------
        case .arizona:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (ARS §15-701.01 economics and financial literacy)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and investing",
                    "Credit scores and debt",
                    "Banking and financial institutions",
                    "Taxes — federal and Arizona state",
                    "Insurance"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Arizona requires financial literacy instruction as part of its economics standards (HB 2288, 2022). A dedicated semester course is strongly encouraged. Arizona's flat 2.5% income tax (as of 2023, reduced from prior graduated rates) is relevant curriculum content. Arizona's minimum wage is among the highest in the Sun Belt.",
                aiCoachFacts: [
                    "Arizona has a 2.5% flat state income tax as of 2023 — one of the lowest flat rates in the country.",
                    "Arizona's minimum wage is indexed to inflation each January — $15.15/hr in 2026; check Arizona's labor site for the current figure.",
                    "Work permits (Certificates of Employment) are required for minors under 16 in Arizona.",
                    "Arizona has a state sales tax of 5.6% plus local taxes — total can exceed 10% in some cities.",
                    "Arizona allows teens to open custodial UTMA accounts and youth checking accounts at 13+.",
                    "Arizona's 529 plan (AZ529) allows a state income tax deduction of up to $2,000/yr (single) or $4,000/yr (joint).",
                    "Arizona has no estate or inheritance tax.",
                    "Teens 16-17 can work up to 8 hours on non-school days without a work permit in Arizona.",
                    "Arizona's hot climate creates high utility costs — energy budgeting is locally relevant.",
                    "The Phoenix metro area has one of the fastest-growing housing costs in the US — critical financial context."
                ]
            )

        // ----------------------------------------------------------------
        // ARKANSAS
        // ----------------------------------------------------------------
        case .arkansas:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (Arkansas Personal Finance Standards, Act 511 of 2023)",
                requiredTopics: [
                    "Earning and income",
                    "Budgeting",
                    "Saving and investing",
                    "Credit and borrowing",
                    "Insurance",
                    "Taxes — Arkansas state income tax",
                    "Consumer protection"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Arkansas passed Act 511 of 2023 mandating a standalone half-credit personal finance course for high school graduation beginning 2024-25. Arkansas follows AFNCE-influenced standards. No work permit required but employer must keep age documentation on file.",
                aiCoachFacts: [
                    "Arkansas has a graduated state income tax with a top rate of 3.9% (cut repeatedly in recent years, down from 5.9%).",
                    "Arkansas's minimum wage is $11.00/hr (set by a 2018 ballot initiative) — above the federal floor.",
                    "Arkansas has one of the highest combined sales tax rates in the nation (~9.48% avg including local).",
                    "No work permit required in Arkansas, but employers must verify age for workers under 16.",
                    "Arkansas teens can participate in the GIFT College Investing Plan (Arkansas 529) with a state deduction.",
                    "Arkansas is home to Walmart HQ — local retail and supply-chain careers are economically dominant.",
                    "Arkansas has no estate tax and is considered a low-cost-of-living state.",
                    "Arkansas has cut its state sales tax on groceries to essentially zero (the last 0.125% state rate was repealed effective 2026) — though local grocery taxes may still apply.",
                    "Custodial UTMA accounts are available for teen savers in Arkansas.",
                    "Arkansas's agricultural economy means many teens work in farming — exempted from standard child labor hours under FLSA."
                ]
            )

        // ----------------------------------------------------------------
        // CALIFORNIA
        // ----------------------------------------------------------------
        case .california:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (CA Personal Finance Standards, EC §51284.5; aligned with AFNCE)",
                requiredTopics: [
                    "Income and paycheck literacy",
                    "Budgeting and spending plans",
                    "Credit scores, credit reports, and FICO scores",
                    "Student loan and college financing",
                    "Renting vs. buying housing",
                    "California state income tax (1%-13.3%)",
                    "CalSavers retirement program",
                    "Investing basics (stocks, bonds, ETFs)",
                    "Insurance — health, auto, renters",
                    "Fraud and identity theft prevention"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "California's AB 2927 (2024) requires a standalone semester personal finance course as a graduation requirement for the class of 2031 and beyond, with schools required to offer the course starting in 2027-28. California's progressive income tax (highest top rate in the US at 13.3%) and high cost of living make financial literacy especially critical. Work permits (Permit to Employ and Work) are required until age 18.",
                aiCoachFacts: [
                    "California has the highest state income tax in the US: up to 13.3% on income over $1 million, starting at 1%.",
                    "California's minimum wage is $16.90/hr statewide (2026), indexed annually; most fast-food workers earn a higher sector minimum of $20.00/hr (set April 2024; the state Fast Food Council can raise it).",
                    "Work permits (Statement of Intent to Employ a Minor) are required for ALL minors under 18 in California.",
                    "California has a state sales tax of 7.25% plus local taxes — total can reach 10.75% in some areas.",
                    "CalSavers is California's state-run retirement savings program — employers with 5+ employees must offer it.",
                    "California has no estate tax but has a very high cost of living — median home price exceeds $800,000.",
                    "California teens can open custodial UTMA accounts and some banks offer teen checking at age 13.",
                    "California's ScholarShare 529 has no state income tax deduction (CA doesn't offer this deduction).",
                    "California's Franchise Tax Board (FTB) collects state income tax — teens with W-2 jobs may need to file a CA return; the filing thresholds adjust every year, so check the FTB website's filing-requirement tool.",
                    "California community colleges charge only ~$46/unit — among the lowest in the nation, a key college-funding fact."
                ]
            )

        // ----------------------------------------------------------------
        // COLORADO
        // ----------------------------------------------------------------
        case .colorado:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Colorado Academic Standards: Personal Financial Literacy)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and investing",
                    "Credit and debt",
                    "Financial decision making"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Colorado adopted a standalone personal finance course graduation requirement in 2025, first applying to the class of 2030. Until then, PFL standards remain embedded within economics requirements and districts lead implementation. Colorado's income tax is a flat 4.4%.",
                aiCoachFacts: [
                    "Colorado has a flat 4.4% state income tax rate.",
                    "Colorado's minimum wage is indexed to inflation each January — $15.16/hr in 2026; check Colorado's labor site for the current figure.",
                    "Work permits (Youth Employment Certificate) are required for workers under 16 in Colorado.",
                    "Colorado has a state sales tax of 2.9% — one of the lowest state rates — but local taxes add up to 8%+ in Denver.",
                    "Colorado's CollegeInvest 529 plan offers a state income tax deduction for contributions.",
                    "Colorado has one of the nation's highest rates of outdoor recreation employment — summer and ski-season jobs are common for teens.",
                    "Colorado's housing costs have surged — Denver median home prices exceed $550,000.",
                    "Colorado has no estate tax.",
                    "Teens in Colorado can access custodial UTMA accounts and many banks' teen checking products.",
                    "Colorado's TABOR (Taxpayer's Bill of Rights) limits state revenue growth — affects public services funding teens should understand."
                ]
            )

        // ----------------------------------------------------------------
        // CONNECTICUT
        // ----------------------------------------------------------------
        case .connecticut:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (CT Core Standards: Financial Literacy)",
                requiredTopics: [
                    "Budgeting",
                    "Saving",
                    "Credit and debt",
                    "Taxes — Connecticut income tax",
                    "Insurance"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 16,
                curriculumNotes: "Connecticut adopted a standalone half-credit personal finance course graduation requirement in June 2023, first applying to the class of 2027. Connecticut's work permit limit of 16 hours/week during school is stricter than the federal 18-hour standard.",
                aiCoachFacts: [
                    "Connecticut has a graduated state income tax ranging from 2% to 6.99% (the lowest brackets were cut in 2024).",
                    "Connecticut's minimum wage is indexed annually — $16.94/hr in 2026, one of the highest in New England; check CT's labor site for the current figure.",
                    "Connecticut requires working papers for minors under 16; limit is 16 hours/week during school.",
                    "Connecticut has a 6.35% state sales tax; groceries and prescription drugs are exempt.",
                    "Connecticut has an estate tax, but its exemption now tracks the federal exemption ($15 million as of 2026) — one of the few remaining state estate taxes.",
                    "Connecticut's CHET 529 plan offers a state tax deduction up to $5,000/yr (single) or $10,000/yr (joint).",
                    "Connecticut has among the highest per-capita incomes in the US, driving high housing costs.",
                    "Teen workers in CT cannot work before 6am or after 10pm (before age 16) on school nights.",
                    "Connecticut's hedge fund and financial services industry is concentrated in Fairfield County — relevant career context.",
                    "Custodial UTMA accounts are widely available at Connecticut banks for teen savers."
                ]
            )

        // ----------------------------------------------------------------
        // DELAWARE
        // ----------------------------------------------------------------
        case .delaware:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Delaware PFL Standards embedded in economics)",
                requiredTopics: [
                    "Earning income",
                    "Saving and investing",
                    "Credit",
                    "Budgeting",
                    "Delaware financial institutions context"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Delaware has no standalone PF graduation requirement. PFL is embedded within economics standards. Delaware is unique as the legal home of most US corporations, making business and corporate finance a locally relevant topic. Delaware has no state sales tax.",
                aiCoachFacts: [
                    "Delaware has NO sales tax — one of only five states with no statewide sales tax.",
                    "Delaware's state income tax ranges from 0% to 6.6% (graduated brackets).",
                    "Delaware requires an employment certificate (Ag certificate or standard) for minors under 18.",
                    "Delaware's minimum wage reached $15.00/hr in January 2025 — the final step of its phase-in.",
                    "Delaware is the legal home of more than 65% of Fortune 500 companies, making corporate tax law uniquely relevant.",
                    "Delaware's DCFEA 529 plan (Delaware College Investment Plan) offers a state tax deduction.",
                    "Custodial UTMA accounts are commonly used for teen savings in Delaware.",
                    "Delaware has no estate tax.",
                    "Delaware teens employed in agriculture have modified hour restrictions compared to standard federal rules.",
                    "Delaware's location between NYC and DC makes commuter financial literacy (transit costs, housing) very relevant."
                ]
            )

        // ----------------------------------------------------------------
        // FLORIDA
        // ----------------------------------------------------------------
        case .florida:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (Florida Financial Literacy Act, F.S. §1003.41; NGSSS Financial Literacy Standards)",
                requiredTopics: [
                    "Earning income — wages, payroll taxes, FICA",
                    "Budgeting and money management",
                    "Saving and emergency funds",
                    "Credit scores, credit cards, and loans",
                    "Investing — stocks, bonds, mutual funds",
                    "Insurance — health, auto, renters, homeowners",
                    "Renting vs. buying real estate in Florida",
                    "Fraud, scams, and identity theft",
                    "Filing taxes — federal (no FL state income tax)"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 15,
                curriculumNotes: "Florida's HB 1023 (2022) made personal finance a standalone half-credit graduation requirement beginning with the class of 2023 — one of the first states to act after Virginia. Florida's weekly school-year limit (15 hrs/week for under 16) is stricter than the federal 18-hr standard. Florida has no state income tax. Florida has no state employment-certificate (work permit) system — instead, employers must obtain and keep proof of age for every minor employee.",
                aiCoachFacts: [
                    "Florida has NO state income tax — every dollar earned goes further for Florida teens.",
                    "Florida's minimum wage is $14.00/hr (as of September 2025), rising to $15.00/hr in September 2026 under Amendment 2.",
                    "Florida has no state work-permit system — but employers must keep proof of age on file for every minor employee.",
                    "Florida limits school-year work to 15 hours/week for workers under 16 (stricter than federal 18-hr limit).",
                    "Florida has a 6% state sales tax plus local surtaxes — totaling up to 8% in some counties.",
                    "Florida homeowners pay significant property insurance premiums — among the highest in the nation due to hurricane risk.",
                    "Florida's Florida Prepaid College Plan is a unique state-sponsored program to pre-pay college tuition costs.",
                    "Florida has no estate tax.",
                    "Custodial UTMA accounts are available; Florida Bright Futures Scholarship rewards academic performance.",
                    "Florida's tourism-heavy economy means hospitality/service jobs are extremely common for teen workers."
                ]
            )

        // ----------------------------------------------------------------
        // GEORGIA
        // ----------------------------------------------------------------
        case .georgia:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (Georgia Personal Finance Standards, SB 220 / 2022)",
                requiredTopics: [
                    "Earning income and paychecks",
                    "Budgeting",
                    "Saving and investing",
                    "Credit and debt",
                    "Banking and financial institutions",
                    "Georgia state income tax",
                    "Insurance basics"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Georgia's SB 220 (2022) requires a standalone semester personal finance course for graduation, phasing in starting with the class of 2026. Georgia now has a flat income tax (4.99% as of 2026, with further scheduled cuts toward 3.99%), which simplifies tax calculations for students. Employment certificates are required for minors under 16.",
                aiCoachFacts: [
                    "Georgia has a flat state income tax of 4.99% (2026, accelerated by HB 463) — with further annual cuts toward 3.99% scheduled.",
                    "Georgia's minimum wage is $7.25/hr (federal floor) — one of the states that has not enacted a state increase.",
                    "Work permits (Certificates of Age) are required for workers under 16 in Georgia.",
                    "Georgia has a 4% state sales tax plus local taxes — total typically around 7-8%.",
                    "Georgia's HOPE Scholarship covers tuition at state colleges for students maintaining a 3.0 GPA — a major financial tool.",
                    "Georgia Path2College 529 plan offers a state income tax deduction.",
                    "No estate or inheritance tax in Georgia.",
                    "Custodial UTMA accounts are fully available for teen savers in Georgia.",
                    "Atlanta is a major business hub — Fortune 500 companies like Coca-Cola, Delta, and Home Depot are headquartered there.",
                    "Georgia has a film and TV production tax credit — entertainment industry careers are a growing teen employment sector."
                ]
            )

        // ----------------------------------------------------------------
        // HAWAII
        // ----------------------------------------------------------------
        case .hawaii:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Hawaii Content and Performance Standards III)",
                requiredTopics: [
                    "Budgeting",
                    "Saving",
                    "Credit",
                    "Hawaii cost-of-living awareness",
                    "Taxes — Hawaii state income tax"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Hawaii has no standalone PF graduation mandate as of 2025. PFL is embedded within economics/social studies. Hawaii has one of the highest costs of living in the US, making budgeting and savings literacy especially important. Hawaii's income tax has a top rate of 11% — one of the highest in the nation.",
                aiCoachFacts: [
                    "Hawaii has a graduated state income tax from 1.4% to 11% — the second-highest top rate in the US.",
                    "Hawaii's minimum wage is $16.00/hr (since January 2026), rising to $18/hr by 2028 under HB 2510.",
                    "No formal work permit is required in Hawaii for teens, but federal FLSA rules apply.",
                    "Hawaii has a 4% General Excise Tax (GET) on most goods and services — functionally similar to a sales tax but applied at the business level.",
                    "Hawaii's cost of living is among the highest in the US — median home price exceeds $800,000.",
                    "Hawaii's HI529 plan allows a state tax deduction of up to $4,000/yr per beneficiary.",
                    "Hawaii HAS an estate tax (exemption around $5.49 million) but NO inheritance tax.",
                    "Teens in Hawaii often work in tourism and hospitality — tips are taxable income.",
                    "Custodial UTMA accounts are available at Hawaii banks.",
                    "Hawaii's isolation means shipping costs inflate prices — grocery budgeting is essential knowledge for teens."
                ]
            )

        // ----------------------------------------------------------------
        // IDAHO
        // ----------------------------------------------------------------
        case .idaho:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Idaho Content Standards: Social Studies / Economics)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving",
                    "Credit basics"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Idaho has no standalone PF graduation mandate. PFL topics are embedded in economics standards. Idaho's income tax is a flat rate that has been cut repeatedly in recent years (about 5.3% as of 2025). Work permits are required for minors under 16 in Idaho.",
                aiCoachFacts: [
                    "Idaho has a flat state income tax of about 5.3% (cut again in 2025, down from 5.8%).",
                    "Idaho's minimum wage is $7.25/hr (federal floor).",
                    "Work permits (Employment Certificate) are required for workers under 16 in Idaho.",
                    "Idaho has a 6% state sales tax; groceries are taxed but residents get a grocery credit on their tax return.",
                    "Idaho's IDeal 529 plan offers a state income tax deduction for contributions.",
                    "Idaho's economy is driven by agriculture, tech (Boise metro), and outdoor recreation.",
                    "Boise's housing costs have surged significantly — among the fastest-appreciating markets in the US.",
                    "Idaho has no estate tax.",
                    "Custodial UTMA accounts are widely available in Idaho.",
                    "Teens in Idaho often find agricultural employment — these jobs have modified federal labor law protections."
                ]
            )

        // ----------------------------------------------------------------
        // ILLINOIS
        // ----------------------------------------------------------------
        case .illinois:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (Illinois Financial Literacy Act, SB 1792 / 2021)",
                requiredTopics: [
                    "Earning income and Illinois income tax",
                    "Budgeting",
                    "Saving and banking",
                    "Credit and debt",
                    "Investing",
                    "Insurance",
                    "Taxes — state and federal",
                    "Consumer protection and rights"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 24,
                curriculumNotes: "Illinois SB 1792 (2021) made personal finance a standalone half-credit graduation requirement beginning with the class of 2024. Illinois allows teens 14-15 to work up to 24 hours/week during school year under certain conditions — more permissive than the federal 18-hr guideline for some categories. Work permits (Employment Certificate) are required for workers under 16. Illinois has a 4.95% flat income tax.",
                aiCoachFacts: [
                    "Illinois has a flat 4.95% state income tax — the state constitution prohibits graduated income tax rates.",
                    "Illinois's minimum wage reached $15.00/hr in January 2025 — the final step of its phase-in.",
                    "Employment certificates (work permits) are required for workers under 16 in Illinois.",
                    "Illinois has a 6.25% state sales tax; the statewide 1% grocery tax was eliminated January 1, 2026 (though some localities may levy their own 1%).",
                    "Illinois has an estate tax on estates over $4 million; there are no local income taxes in Illinois.",
                    "Illinois Bright Start 529 plan offers a state tax deduction of up to $10,000 (single) or $20,000 (joint).",
                    "Chicago's cost of living is high relative to the rest of Illinois — regional variation is significant.",
                    "Custodial UTMA accounts are widely available at Illinois banks.",
                    "Illinois's property taxes are among the highest in the nation, affecting housing costs.",
                    "Teens working in Chicago are subject to Chicago's local minimum wage — higher than the state rate and indexed annually (about $16.60/hr as of mid-2025)."
                ]
            )

        // ----------------------------------------------------------------
        // INDIANA
        // ----------------------------------------------------------------
        case .indiana:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (Indiana Financial Literacy Standards, HEA 1056 / 2021)",
                requiredTopics: [
                    "Earning income and paychecks",
                    "Budgeting",
                    "Saving and banking",
                    "Credit and loans",
                    "Investing — stocks, bonds, retirement",
                    "Insurance",
                    "Indiana state income tax",
                    "Filing federal and state returns"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Indiana HEA 1056 (2021) requires a standalone semester personal finance course for graduation beginning 2023-24. Indiana's flat income tax keeps falling — 3.00% in 2025 and 2.95% in 2026 — among the lowest in the nation, simplifying tax calculations. Work permits (Employability Certificate) required for workers under 18.",
                aiCoachFacts: [
                    "Indiana has a flat state income tax of 2.95% (2026, down from 3.00% in 2025) — one of the lowest rates in the US.",
                    "Indiana's minimum wage is $7.25/hr (federal floor) with no state increase.",
                    "Employability Certificates (work permits) are required for ALL workers under 18 in Indiana.",
                    "Indiana has a 7% state sales tax — one of the highest single-rate state sales taxes in the US.",
                    "Indiana's CollegeChoice 529 plan offers a state tax credit of 20% on contributions up to $7,500 (a maximum credit of $1,500).",
                    "Indiana has no estate or inheritance tax (inheritance tax was repealed in 2013).",
                    "Custodial UTMA accounts are widely available at Indiana banks.",
                    "Indiana's manufacturing economy (automotive, steel, life sciences) provides strong teen employment prospects.",
                    "Local income taxes exist in every Indiana county — teens must account for these on their returns.",
                    "Indiana's cost of living is among the lowest in the Midwest — housing affordability is a relative strength."
                ]
            )

        // ----------------------------------------------------------------
        // IOWA
        // ----------------------------------------------------------------
        case .iowa:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (Iowa Financial Literacy Act, SF 2315 / 2014; updated HF 616 / 2023)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and investing",
                    "Credit and debt management",
                    "Banking and financial institutions",
                    "Iowa income tax",
                    "Insurance",
                    "Consumer decision making"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Iowa was one of the early adopters of a personal finance graduation requirement (SF 2315, 2014). Updated 2023 legislation strengthened the requirement. Iowa moved to a flat 3.8% income tax in 2025. No formal work permit required but federal FLSA age documentation rules apply.",
                aiCoachFacts: [
                    "Iowa has a flat 3.8% state income tax (since 2025, down from graduated rates that once topped 8.98%).",
                    "Iowa's minimum wage is $7.25/hr (federal floor); state law preempts local minimum wage increases.",
                    "No formal work permit is required in Iowa, but federal FLSA age documentation rules still apply.",
                    "Iowa has a 6% state sales tax; most grocery food is exempt.",
                    "Iowa's 529 plans offer a state income tax deduction per beneficiary, with the cap indexed annually — check the current year's limit.",
                    "Iowa's agricultural economy means many teens work in farming — exempted from some FLSA hour restrictions.",
                    "Iowa has no estate tax, and its inheritance tax was fully phased out as of January 1, 2025.",
                    "Custodial UTMA accounts are available at Iowa banks.",
                    "Iowa's cost of living is low relative to national averages — housing, food, and transportation are affordable.",
                    "Iowa's pork, corn, and soybean production are globally significant — commodity price literacy is locally relevant."
                ]
            )

        // ----------------------------------------------------------------
        // KANSAS
        // ----------------------------------------------------------------
        case .kansas:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Kansas Personal Finance Standards within economics)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving",
                    "Credit basics",
                    "Taxes — Kansas income tax"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Kansas has no standalone PF graduation mandate as of 2025. PFL is embedded within economics courses. A 2024 special session moved Kansas to a simplified two-bracket income tax (5.2% and 5.58%). No formal work permit required in Kansas.",
                aiCoachFacts: [
                    "Kansas has a two-bracket state income tax of 5.2% and 5.58% (simplified from three brackets in a 2024 special session).",
                    "Kansas's minimum wage is $7.25/hr (federal floor).",
                    "No formal work permit is required in Kansas — employers must keep age documentation on file.",
                    "Kansas has a 6.5% state sales tax; groceries were taxed but food tax was eliminated in 2025 (phase-out completed).",
                    "Kansas's Learning Quest 529 plan allows a state tax deduction for contributions.",
                    "Kansas has no estate or inheritance tax.",
                    "Custodial UTMA accounts are available at Kansas banks.",
                    "Kansas's agricultural economy provides significant teen employment in farming.",
                    "Kansas's cost of living is low — housing is notably affordable compared to coastal states.",
                    "Wichita is a major aerospace manufacturing hub — relevant career and STEM financial context."
                ]
            )

        // ----------------------------------------------------------------
        // KENTUCKY
        // ----------------------------------------------------------------
        case .kentucky:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (Kentucky Academic Standards: Personal Finance)",
                requiredTopics: [
                    "Earning income and paychecks",
                    "Budgeting",
                    "Saving and banking",
                    "Credit and debt",
                    "Investing",
                    "Kentucky income tax",
                    "Insurance basics"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Kentucky has required financial literacy for graduation since HB 132 (2018), beginning with the class of 2024, and in March 2025 strengthened this to a standalone personal finance course requirement phasing in by 2030. Kentucky's flat income tax keeps stepping down via revenue triggers — 4% in 2024-25 and 3.5% in 2026. Work permits required for workers under 16.",
                aiCoachFacts: [
                    "Kentucky has a flat 3.5% state income tax (2026, stepped down from 4% via revenue triggers).",
                    "Kentucky's minimum wage is $7.25/hr (federal floor).",
                    "Work permits (Age Certificates) are required for workers under 16 in Kentucky.",
                    "Kentucky has a 6% state sales tax; groceries are exempt.",
                    "Kentucky's KEES (Kentucky Educational Excellence Scholarship) rewards academic performance — important financial aid tool.",
                    "Kentucky Educational Savings Plan Trust (Kentucky 529) offers a state tax deduction.",
                    "Kentucky has no estate tax (repealed in 2005).",
                    "Custodial UTMA accounts are widely available in Kentucky.",
                    "Kentucky's bourbon, automotive manufacturing (Toyota, Ford), and horse-breeding industries dominate local employment.",
                    "Louisville and Lexington's housing markets remain among the most affordable of major metro areas."
                ]
            )

        // ----------------------------------------------------------------
        // LOUISIANA
        // ----------------------------------------------------------------
        case .louisiana:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Louisiana Grade-Level Expectations: economics and personal finance)",
                requiredTopics: [
                    "Budgeting",
                    "Saving",
                    "Credit",
                    "Louisiana state income tax",
                    "Consumer protection"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Louisiana's HB 103 (2023) requires a one-unit Financial Literacy course for high school graduation, first applying to students graduating in 2026-27. Louisiana replaced its graduated income tax with a flat 3% rate effective January 1, 2025. Work permits (Minor's Employment Certificate) required for workers under 16.",
                aiCoachFacts: [
                    "Louisiana has a flat 3% state income tax (since January 2025, replacing the old 1.85%-4.25% graduated brackets).",
                    "Louisiana's minimum wage is $7.25/hr (federal floor).",
                    "Employment certificates are required for workers under 16 in Louisiana.",
                    "Louisiana raised its state sales tax to 5% in 2025 — combined with local taxes, rates average around 10%, among the highest nationally.",
                    "Louisiana's START Saving Program (529) offers a state income tax deduction.",
                    "Louisiana has no estate tax.",
                    "Custodial UTMA accounts are available at Louisiana banks.",
                    "Louisiana's TOPS (Taylor Opportunity Program for Students) scholarship covers tuition at LA public colleges for qualifying students.",
                    "Louisiana's oil and gas, fishing, and tourism industries are major teen employment sectors.",
                    "Louisiana's high flood and hurricane risk means insurance literacy — especially flood insurance — is uniquely important."
                ]
            )

        // ----------------------------------------------------------------
        // MAINE
        // ----------------------------------------------------------------
        case .maine:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Maine Learning Results: Economics / Financial Literacy)",
                requiredTopics: [
                    "Budgeting",
                    "Saving",
                    "Credit",
                    "Maine income tax",
                    "Consumer decision making"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Maine has no standalone PF graduation mandate as of 2025. PFL is embedded in social studies standards. Maine has relatively high income tax rates for a small state. Work permits (Employment Certificates) required for workers under 16.",
                aiCoachFacts: [
                    "Maine has a graduated state income tax from 5.8% to 7.15%.",
                    "Maine's minimum wage is indexed annually to inflation — $15.10/hr in 2026; check Maine's labor site for the current figure.",
                    "Employment certificates are required for workers under 16 in Maine.",
                    "Maine has a 5.5% state sales tax; groceries are exempt.",
                    "Maine's NextGen 529 plan offers a state income tax deduction for contributions.",
                    "Maine has an estate tax only on estates above an exemption of several million dollars (indexed annually — in the $6-7 million range recently).",
                    "Custodial UTMA accounts are available at Maine banks.",
                    "Maine's economy is driven by tourism, fishing, agriculture, and forestry — seasonal employment is common for teens.",
                    "Maine's rural population means limited access to financial institutions — online banking literacy is especially important.",
                    "Maine's high healthcare costs make health insurance literacy particularly relevant for teens."
                ]
            )

        // ----------------------------------------------------------------
        // MARYLAND
        // ----------------------------------------------------------------
        case .maryland:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Maryland College and Career-Ready Standards: Personal Financial Literacy)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and investing",
                    "Credit and debt",
                    "Maryland state income tax",
                    "Insurance"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Maryland has no standalone PF graduation mandate as of 2025. SB 1108 (2022) required a task force to study implementation; legislation has been proposed. PFL is embedded within economics. Maryland has a graduated income tax plus a local income tax (county-level) that adds 2-3% more.",
                aiCoachFacts: [
                    "Maryland has a graduated state income tax (2% to 5.75% for most filers, with new higher brackets on incomes over $500,000 added in 2025), PLUS a county income tax of roughly 2.25-3.2%.",
                    "Maryland's minimum wage is $15.00/hr statewide (since January 2024).",
                    "Employment certificates (work permits) are required for workers under 16 in Maryland.",
                    "Maryland has a 6% state sales tax; groceries and prescription drugs are exempt.",
                    "Maryland has an estate tax on estates over $5 million.",
                    "Maryland's College Investment Plan (529) allows a state tax deduction of up to $2,500 per beneficiary per year.",
                    "Custodial UTMA accounts are widely available in Maryland.",
                    "Maryland's proximity to DC creates unique federal employment and contracting career opportunities.",
                    "Maryland's crab, seafood, and agriculture industries provide teen employment in rural areas.",
                    "Maryland's 'EXCELS' child care scholarship and CDA programs may be relevant for teens with dependents."
                ]
            )

        // ----------------------------------------------------------------
        // MASSACHUSETTS
        // ----------------------------------------------------------------
        case .massachusetts:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (MA Curriculum Frameworks: Economics / Personal Finance)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving",
                    "Credit",
                    "Massachusetts state income tax",
                    "Millionaires tax (Question 1, 2022)"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Massachusetts has no standalone PF graduation mandate as of 2025. PFL is embedded in economics standards. Massachusetts passed Question 1 (2022) imposing an additional 4% surtax on income over $1 million — a unique 'Millionaires Tax' that is curriculum-relevant. Work permits (Educational Work Permits) required for workers under 18.",
                aiCoachFacts: [
                    "Massachusetts has a 5% flat state income tax, plus an additional 4% surtax on income over $1 million (Question 1, 2022).",
                    "Massachusetts's minimum wage is $15.00/hr (unchanged since 2023); tipped employees have a separate tipped minimum wage.",
                    "Educational Work Permits are required for ALL workers under 18 in Massachusetts.",
                    "Massachusetts has a 6.25% state sales tax; groceries and clothing under $175 are exempt.",
                    "Massachusetts has an estate tax on estates over $2 million — one of the lowest thresholds nationally.",
                    "Massachusetts U.Fund 529 plan offers a state tax deduction of up to $1,000 (single) or $2,000 (joint) — relatively low limit.",
                    "Custodial UTMA accounts are widely available at Massachusetts banks.",
                    "Massachusetts's world-class university ecosystem (Harvard, MIT, Tufts) drives high student loan awareness.",
                    "Boston's cost of living is among the highest in the US — housing costs exceed $3,000/month median rent.",
                    "Massachusetts banned discrimination in hiring based on credit history — important consumer rights context."
                ]
            )

        // ----------------------------------------------------------------
        // MICHIGAN
        // ----------------------------------------------------------------
        case .michigan:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Michigan Merit Curriculum: Economics / Personal Finance)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and investing",
                    "Credit and debt",
                    "Michigan state income tax",
                    "Insurance"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Michigan's HB 5190 (Public Act 212 of 2022) requires a half-credit personal finance course for graduation, first applying to the class of 2028 (students entering 8th grade in 2023). Work permits (Age Certificate) required for workers under 18.",
                aiCoachFacts: [
                    "Michigan has a flat 4.25% state income tax (a one-year revenue trigger briefly cut it to 4.05% for 2023 only).",
                    "Michigan's minimum wage is $13.73/hr (since January 2026), rising to $15.00/hr in January 2027 under the 2025 wage law.",
                    "Age Certificates (work permits) are required for ALL workers under 18 in Michigan.",
                    "Michigan has a 6% state sales tax; groceries are exempt.",
                    "Michigan Education Savings Program (MESP 529) offers a state tax deduction of up to $5,000 (single) or $10,000 (joint).",
                    "Michigan has no estate or inheritance tax (repealed in 1993).",
                    "Custodial UTMA accounts are widely available at Michigan banks.",
                    "Detroit's automotive industry (GM, Ford, Stellantis) is a major employer — manufacturing careers are locally relevant.",
                    "Michigan's No-Fault auto insurance is unique — it requires Personal Injury Protection (PIP) on every auto policy.",
                    "Michigan's Earned Income Tax Credit (EITC) is 30% of the federal credit (since tax year 2023) — a big boost for working teens and families."
                ]
            )

        // ----------------------------------------------------------------
        // MINNESOTA
        // ----------------------------------------------------------------
        case .minnesota:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Minnesota Academic Standards: Economics / Personal Finance)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and investing",
                    "Credit",
                    "Minnesota income tax (top rate 9.85%)",
                    "Insurance"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Minnesota adopted a personal finance course graduation requirement in May 2023, first applying to the class of 2028. Minnesota has one of the highest state income tax top rates in the US at 9.85%. No formal work permit required in Minnesota but age documentation rules apply.",
                aiCoachFacts: [
                    "Minnesota has a graduated state income tax from 5.35% to 9.85% — one of the highest top rates in the US.",
                    "Minnesota abolished its lower small-employer wage tier on January 1, 2025 — one statewide minimum wage now applies to nearly all employers ($11.41/hr in 2026, indexed each January).",
                    "No formal work permit is required in Minnesota — employers must keep age records.",
                    "Minnesota has a 6.875% state sales tax; groceries, prescription drugs, and clothing are exempt.",
                    "Minnesota has an estate tax on estates over $3 million.",
                    "Minnesota College Savings Plan (MCSP 529) does not offer a state tax deduction for contributions.",
                    "Custodial UTMA accounts are available at Minnesota banks.",
                    "The Twin Cities (Minneapolis-St. Paul) are a major financial and retail hub — Target, Best Buy, and UnitedHealth Group are headquartered here.",
                    "Minnesota recently enacted a tax on Social Security benefits for higher-income retirees — relevant for financial planning education.",
                    "Minneapolis and St. Paul set their own city minimum wages — higher than the state rate and indexed annually."
                ]
            )

        // ----------------------------------------------------------------
        // MISSISSIPPI
        // ----------------------------------------------------------------
        case .mississippi:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (Mississippi Personal Finance Standards, HB 718 / 2018; strengthened 2022)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and banking",
                    "Credit and debt",
                    "Mississippi income tax",
                    "Insurance basics",
                    "Consumer protection"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Mississippi made personal finance a graduation requirement via HB 718 (2018), one of the earlier state mandates. Mississippi's flat income tax is stepping down each year (4% in 2026), with a 2025 law charting a path to 3% by 2030 and eventual elimination — a significant curriculum point. Work permits required for workers under 16.",
                aiCoachFacts: [
                    "Mississippi's flat income tax is 4% (2026) and falling — a 2025 law steps it down toward 3% by 2030 with a path to eventual elimination, so teens entering the workforce will see this transition.",
                    "Mississippi's minimum wage is $7.25/hr (federal floor).",
                    "Work permits are required for workers under 16 in Mississippi.",
                    "Mississippi has a 7% state sales tax on most goods; groceries are taxed at the full rate.",
                    "Mississippi Affordable College Savings (MACS 529) plan offers a state tax deduction.",
                    "Mississippi has no estate tax.",
                    "Custodial UTMA accounts are available at Mississippi banks.",
                    "Mississippi has the lowest per-capita income of any US state — financial literacy is especially impactful here.",
                    "Mississippi's agricultural sector (cotton, poultry, soybeans) employs many teens — farm labor has different FLSA protections.",
                    "Mississippi ranks among states with the highest payday lending usage — predatory lending literacy is critical."
                ]
            )

        // ----------------------------------------------------------------
        // MISSOURI
        // ----------------------------------------------------------------
        case .missouri:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (Missouri Personal Finance Standards, RSMo §170.015)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and investing",
                    "Credit and debt",
                    "Banking",
                    "Missouri income tax",
                    "Insurance",
                    "Consumer decision making",
                    "Filing taxes"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Missouri has required personal finance as a graduation requirement since 2010 (RSMo §170.015), making it one of the longest-standing state mandates in the country. Missouri keeps trimming its top income tax rate via revenue triggers (about 4.7% in 2025). Proposition A (2024) raised the minimum wage to $13.75 in 2025 and $15.00 in 2026. No formal work permit required in Missouri.",
                aiCoachFacts: [
                    "Missouri has a graduated state income tax with a top rate of 4.7% (unchanged for 2026) — reduced from 5.4% in recent years, with further trigger-based cuts possible.",
                    "Missouri's minimum wage is $15.00/hr (2026) under Proposition A (up from $13.75 in 2025); note that state law preempts cities like KC and St. Louis from setting their own minimum wages.",
                    "No formal work permit is required in Missouri — employers must keep age verification records.",
                    "Missouri has a 4.225% state sales tax plus local taxes — total averages around 8-9%.",
                    "Missouri's MOST 529 plan allows a state tax deduction of up to $8,000 (single) or $16,000 (joint).",
                    "Missouri has no estate or inheritance tax.",
                    "Custodial UTMA accounts are available at Missouri banks.",
                    "Missouri's economy includes agriculture (soybeans, corn, cattle), aerospace (Boeing in St. Louis), and healthcare.",
                    "Kansas City and St. Louis are two distinct metro areas with significantly different costs of living.",
                    "Missouri was among the first states to mandate personal finance education — it has over a decade of implementation experience."
                ]
            )

        // ----------------------------------------------------------------
        // MONTANA
        // ----------------------------------------------------------------
        case .montana:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Montana Common Core: Personal Finance within social studies)",
                requiredTopics: [
                    "Budgeting",
                    "Saving",
                    "Credit basics",
                    "Montana income tax"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Montana has no standalone PF graduation mandate as of 2025. PFL is embedded in social studies/economics. Montana has no statewide sales tax — one of only five such states. Montana moved to a two-bracket income tax (4.7% and 5.9%) in 2024, with the top rate cut further for 2026. No formal work permit required.",
                aiCoachFacts: [
                    "Montana has NO statewide sales tax — one of only five states with no sales tax.",
                    "Montana has a two-bracket state income tax (4.7% and 5.9% since 2024), with the top rate cut to about 5.65% for 2026 under recent legislation.",
                    "Montana's minimum wage is indexed to inflation each January — $10.85/hr in 2026; check Montana's labor site for the current figure.",
                    "No formal work permit is required in Montana — federal FLSA rules apply.",
                    "Montana's CollegeSure / Achieve Montana 529 plan allows a state tax deduction of up to $3,000 (single) or $6,000 (joint).",
                    "Montana has no estate or inheritance tax.",
                    "Custodial UTMA accounts are available at Montana banks.",
                    "Montana's outdoor recreation, agriculture, and tourism sectors provide teen employment.",
                    "Montana's rural geography means many residents drive long distances — vehicle ownership and insurance costs are high.",
                    "Montana has one of the lowest population densities in the US — access to financial institutions and in-person banking may be limited."
                ]
            )

        // ----------------------------------------------------------------
        // NEBRASKA
        // ----------------------------------------------------------------
        case .nebraska:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Nebraska Social Studies Standards: Economics / PFL)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving",
                    "Credit",
                    "Nebraska income tax"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Nebraska has no standalone PF graduation mandate as of 2025. PFL is embedded within social studies/economics standards. Nebraska enacted LB 754 (2023) to reduce and eventually flatten its income tax to 3.99% by 2027. No formal work permit required in Nebraska.",
                aiCoachFacts: [
                    "Nebraska is cutting its top income tax rate every year (about 4.55% in 2026) on the way to 3.99% by 2027.",
                    "Nebraska's minimum wage reached $15.00/hr in January 2026 — the final step of its 2022 ballot initiative.",
                    "No formal work permit is required in Nebraska — employers verify age via documentation.",
                    "Nebraska has a 5.5% state sales tax plus local taxes — groceries are subject to the full rate.",
                    "Nebraska's NEST 529 plan offers a state tax deduction of up to $10,000 (single) or $20,000 (joint).",
                    "Nebraska has no estate tax (phased out in 2023); inheritance tax remains but is being reduced.",
                    "Custodial UTMA accounts are available at Nebraska banks.",
                    "Nebraska's agricultural economy (beef, corn, soybeans) provides substantial teen farm employment.",
                    "Omaha hosts Warren Buffett's Berkshire Hathaway HQ — investing as a career concept is locally salient.",
                    "Nebraska's cost of living is below the national average — housing remains relatively affordable in Omaha and Lincoln."
                ]
            )

        // ----------------------------------------------------------------
        // NEVADA
        // ----------------------------------------------------------------
        case .nevada:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Nevada Academic Content Standards: Economics / Personal Finance)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and banking",
                    "Credit",
                    "No state income tax awareness",
                    "Gambling and financial risk (locally relevant)"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Nevada has no standalone PF graduation mandate as of 2025. SB 428 (2021) directed curriculum development for PFL but did not create a graduation requirement. Nevada has no state income tax. Gambling is legal for adults 21+ and gaming industry context is important locally — teaching probability and financial risk is uniquely relevant. Work permits required for workers under 16.",
                aiCoachFacts: [
                    "Nevada has NO state income tax — one of nine states without it.",
                    "Nevada PROHIBITS tip credits — tipped workers must be paid the full $12.00/hr minimum wage BEFORE tips, unlike most states. That's great news for teen servers and hospitality workers.",
                    "Work permits (Employment Certificates) are required for workers under 16 in Nevada.",
                    "Nevada has a 6.85% state sales tax plus local taxes — Clark County (Las Vegas) total is 8.375%.",
                    "Nevada has no estate or inheritance tax.",
                    "Nevada's College Savings Plans of Nevada (Vanguard 529) have no state tax deduction since there's no state income tax.",
                    "Custodial UTMA accounts are widely available at Nevada banks.",
                    "Nevada's gaming industry employs workers 21+ only — but hospitality, retail, and food service employ many teens.",
                    "Las Vegas's boom-and-bust economic cycles are an important financial resilience lesson — emergency fund planning is critical.",
                    "Nevada's housing costs have surged dramatically — Las Vegas median home prices have roughly doubled in five years."
                ]
            )

        // ----------------------------------------------------------------
        // NEW HAMPSHIRE
        // ----------------------------------------------------------------
        case .newHampshire:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (NH K-12 Social Studies Curriculum Framework)",
                requiredTopics: [
                    "Budgeting",
                    "Saving",
                    "Credit basics",
                    "No state income tax on wages awareness"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "New Hampshire has no standalone PF graduation mandate as of 2025. PFL is embedded in social studies. NH has no income tax on wages (only investment income was taxed via the Interest and Dividends Tax, which was fully repealed as of Jan 1, 2025). No state sales tax. Work permits (Employment Certificates) required for workers under 18.",
                aiCoachFacts: [
                    "New Hampshire has NO income tax on wages (the Interest and Dividends Tax was fully repealed January 1, 2025).",
                    "New Hampshire has NO state sales tax — one of only five states without one.",
                    "Employment certificates are required for ALL workers under 18 in New Hampshire.",
                    "New Hampshire's minimum wage is $7.25/hr (federal floor).",
                    "New Hampshire has no estate or inheritance tax (estate tax repealed in 2003).",
                    "NH's UNIQUE 529 plan (managed by Fidelity) is available to all US residents — no state tax benefit since there's no income tax.",
                    "Custodial UTMA accounts are widely available in New Hampshire.",
                    "New Hampshire compensates for no income/sales tax with some of the highest property taxes in the nation.",
                    "Boston's proximity makes commuting a significant financial consideration for southern NH residents.",
                    "New Hampshire's 'Live Free or Die' culture reflects strong emphasis on individual financial responsibility."
                ]
            )

        // ----------------------------------------------------------------
        // NEW JERSEY
        // ----------------------------------------------------------------
        case .newJersey:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (NJ Student Learning Standards: Personal Finance)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and investing",
                    "Credit and debt",
                    "New Jersey income tax",
                    "Insurance"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "New Jersey has no standalone PF graduation mandate as of 2025. PFL is embedded in its social studies standards. NJ has a very high income tax top rate (10.75%) and extremely high property taxes. Work permits (Certificates of Employment) required for workers under 16.",
                aiCoachFacts: [
                    "New Jersey has a graduated income tax from 1.4% to 10.75% — one of the highest top rates in the US.",
                    "New Jersey's minimum wage is indexed annually — $15.92/hr for most workers in 2026; check NJ's labor site for the current figure.",
                    "Certificates of Employment are required for workers under 16 in New Jersey.",
                    "New Jersey has a 6.625% state sales tax; groceries are exempt.",
                    "New Jersey has the highest property taxes in the US — average effective rate over 2.2%.",
                    "New Jersey has NO estate tax (it was repealed January 1, 2018) but still has an inheritance tax on transfers to non-immediate-family heirs.",
                    "New Jersey's NJBEST 529 plan now offers a state tax deduction of up to $10,000/yr for households with income under $200,000.",
                    "Custodial UTMA accounts are widely available in New Jersey.",
                    "New Jersey's proximity to NYC and Philadelphia means many residents commute — transportation costs are significant.",
                    "New Jersey's pharmaceutical and financial services industries provide strong career paths for teens planning college."
                ]
            )

        // ----------------------------------------------------------------
        // NEW MEXICO
        // ----------------------------------------------------------------
        case .newMexico:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (NM Social Studies Standards: Financial Literacy)",
                requiredTopics: [
                    "Budgeting",
                    "Saving",
                    "Credit",
                    "New Mexico income tax",
                    "Consumer protection"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "New Mexico has no standalone PF graduation mandate as of 2025. PFL is embedded within economics standards. New Mexico has a graduated income tax and introduced a child tax credit for lower-income families in recent years. Work permits required for workers under 16.",
                aiCoachFacts: [
                    "New Mexico has a graduated state income tax topping out at 5.9% (brackets were restructured starting in 2025).",
                    "New Mexico's minimum wage is $12.00/hr (unchanged since 2023); Santa Fe sets a higher local rate.",
                    "Work permits are required for workers under 16 in New Mexico.",
                    "New Mexico has a 5% state gross receipts tax (similar to sales tax, applied to businesses); effective consumer rate is ~7.5-9% with local add-ons.",
                    "New Mexico's Education Trust Fund (529) allows a state tax deduction for contributions.",
                    "New Mexico has no estate or inheritance tax.",
                    "Custodial UTMA accounts are available at New Mexico banks.",
                    "New Mexico's economy is heavily influenced by federal government spending (military bases, national labs like Sandia and Los Alamos).",
                    "New Mexico has a high poverty rate — financial literacy programs have outsized community impact here.",
                    "New Mexico's Native American tribal nations have sovereign economic structures that affect teens living in those communities."
                ]
            )

        // ----------------------------------------------------------------
        // NEW YORK
        // ----------------------------------------------------------------
        case .newYork:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "State-specific (NYSED Personal Finance Education framework)",
                requiredTopics: [
                    "Earning income — wages, tips, freelance",
                    "New York State and City income taxes",
                    "Budgeting in a high-cost city",
                    "Saving and banking",
                    "Credit scores and credit cards",
                    "Renting in NYC — security deposits, leases, tenant rights",
                    "Student loans and FAFSA",
                    "Investing — intro to markets",
                    "Insurance — health, renters, auto",
                    "Fraud, scams, and identity theft"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "New York's Board of Regents adopted regulations (permanently effective March 2026) requiring personal finance instruction for all K-12 public school students, phasing in from 2026-27 — deliverable via standalone courses, embedded coursework, or CTE. A standalone-course graduation mandate has been proposed in the legislature but not enacted. New York City residents face a combined state+city income tax of up to 14.776% on high incomes — the highest combined rate in the US. Working papers required for all minors under 18.",
                aiCoachFacts: [
                    "New York's top state income tax rate is 10.9%; NYC residents pay an additional city tax up to 3.876% — combined can reach 14.776%.",
                    "New York's minimum wage is $17.00/hr in NYC/Long Island/Westchester and $16.00/hr upstate (2026), now indexed to inflation annually.",
                    "Working papers are required for ALL workers under 18 in New York — issued by school officials.",
                    "New York has a 4% state sales tax plus local taxes — NYC rate is 8.875%.",
                    "New York has an estate tax on estates over roughly $7 million (threshold indexed annually), with a 'cliff' effect that taxes the entire estate if its value exceeds the threshold by 5%.",
                    "New York's 529 College Savings Program (NY529 Direct) offers a state tax deduction of up to $5,000 (single) or $10,000 (joint).",
                    "Custodial UTMA accounts are widely available; many NY banks offer teen checking at age 13.",
                    "NYC rental market is among the most expensive globally — understanding leases, tenant rights, and security deposits is critical.",
                    "New York's DREAM Act allows undocumented students to access state financial aid — relevant for diverse communities.",
                    "The NYC subway and bus system makes car ownership optional — transportation budgeting differs significantly from other states."
                ]
            )

        // ----------------------------------------------------------------
        // NORTH CAROLINA
        // ----------------------------------------------------------------
        case .northCarolina:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (NC Essential Standards: Personal Finance, SL 2011-278; strengthened 2021)",
                requiredTopics: [
                    "Earning income and North Carolina income tax",
                    "Budgeting",
                    "Saving and investing",
                    "Credit and debt",
                    "Banking — NC financial institutions",
                    "Insurance",
                    "Filing taxes",
                    "Consumer rights in North Carolina"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "North Carolina has required personal finance as a standalone half-credit graduation requirement since 2011, one of the earliest state mandates in the nation. NC's income tax has been progressively reduced — 4.25% in 2025 and 3.99% in 2026. Work permits (Youth Employment Certificates) required for workers under 18.",
                aiCoachFacts: [
                    "North Carolina has a flat 3.99% state income tax (2026, down from 4.25% in 2025 and 5.25% just a few years ago).",
                    "North Carolina's minimum wage is $7.25/hr (federal floor).",
                    "Youth Employment Certificates are required for ALL workers under 18 in North Carolina.",
                    "North Carolina has a 4.75% state sales tax plus local taxes — typical combined rate is 6.75-7.5%.",
                    "North Carolina's NC 529 Savings Plan allows a state tax deduction for contributions.",
                    "North Carolina has no estate or inheritance tax.",
                    "Custodial UTMA accounts are widely available in North Carolina.",
                    "The Research Triangle (Raleigh-Durham-Chapel Hill) is a top tech and life sciences hub — high-earning career context.",
                    "Charlotte is the second-largest banking center in the US (Bank of America HQ, Truist HQ) — finance careers are locally prominent.",
                    "North Carolina's food and beverage, manufacturing, and pharmaceutical industries also provide strong teen employment context."
                ]
            )

        // ----------------------------------------------------------------
        // NORTH DAKOTA
        // ----------------------------------------------------------------
        case .northDakota:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (ND Content Standards: Social Studies / Economics)",
                requiredTopics: [
                    "Budgeting",
                    "Saving",
                    "Credit basics",
                    "North Dakota income tax"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "North Dakota has no standalone PF graduation mandate as of 2025. PFL is embedded in social studies. North Dakota reduced its top income tax rate to 2.5% in 2023 — among the lowest in the US. No formal work permit required.",
                aiCoachFacts: [
                    "North Dakota has one of the lowest income taxes in the nation — after a 2023 reform, many earners owe 0% on their first bracket, and the top rate is just 2.5%.",
                    "North Dakota's minimum wage is $7.25/hr (federal floor).",
                    "No formal work permit is required in North Dakota — federal FLSA documentation rules apply.",
                    "North Dakota has a 5% state sales tax; groceries are subject to the full rate.",
                    "North Dakota's College SAVE 529 plan allows a state tax deduction for contributions.",
                    "North Dakota has no estate or inheritance tax.",
                    "Custodial UTMA accounts are available at North Dakota banks.",
                    "North Dakota's oil and gas industry (Bakken formation) pays very high wages — local financial context includes energy sector volatility.",
                    "Agriculture dominates rural North Dakota — farm labor has modified federal child labor protections.",
                    "Fargo and Bismarck are growing tech and financial services hubs in what has historically been a rural economy."
                ]
            )

        // ----------------------------------------------------------------
        // OHIO
        // ----------------------------------------------------------------
        case .ohio:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Ohio Learning Standards: Financial Literacy, included in economics)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and investing",
                    "Credit and debt",
                    "Ohio income tax",
                    "Insurance"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Ohio's SB 1 (2021) requires a half-unit standalone personal finance course for graduation, first applying to students who entered 9th grade after July 2022 (roughly the class of 2026). Ohio moved to a flat 2.75% income tax in 2026 after years of rate cuts. Work permits (Age and Schooling Certificates) required for workers under 18.",
                aiCoachFacts: [
                    "Ohio has a flat 2.75% state income tax as of 2026 — graduated rates were phased out after years of cuts.",
                    "Ohio's minimum wage is indexed annually — $11.00/hr in 2026; check Ohio's Commerce Department site for the current figure.",
                    "Age and Schooling Certificates (work permits) are required for ALL workers under 18 in Ohio.",
                    "Ohio has a 5.75% state sales tax plus local taxes — typical combined rate is 7-8%.",
                    "Ohio's CollegeAdvantage 529 plan allows a state tax deduction of up to $4,000 per beneficiary per year.",
                    "Ohio has no estate or inheritance tax (phased out by 2013).",
                    "Custodial UTMA accounts are widely available at Ohio banks.",
                    "Ohio's manufacturing economy (automotive, aerospace, steel) provides strong teen employment in rural and suburban areas.",
                    "Columbus, Cleveland, and Cincinnati are distinct economic hubs with different costs of living and job markets.",
                    "Municipal income taxes are common in Ohio cities — teens working in Columbus pay a 2.5% city income tax on top of state taxes."
                ]
            )

        // ----------------------------------------------------------------
        // OKLAHOMA
        // ----------------------------------------------------------------
        case .oklahoma:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (Oklahoma Personal Financial Literacy Standards, HB 2535 / 2014)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and banking",
                    "Credit and debt",
                    "Oklahoma income tax",
                    "Insurance",
                    "Consumer decision making"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Oklahoma has required personal finance as a graduation requirement since HB 2535 (2014). Oklahoma is reducing its income tax — the top rate fell to 4.5% in 2026, with proposals to eliminate it entirely. No formal work permit required in Oklahoma.",
                aiCoachFacts: [
                    "Oklahoma has a graduated income tax with a top rate of 4.5% (since January 2026, when six brackets were collapsed into three), and there are active proposals to phase the tax out entirely.",
                    "Oklahoma's minimum wage is $7.25/hr (federal floor).",
                    "No formal work permit is required in Oklahoma — employers verify age with documentation.",
                    "Oklahoma has a 4.5% state sales tax plus local taxes — combined rates can exceed 11% in some cities.",
                    "Oklahoma's Oklahoma College Savings Plan (OCSP 529) allows a state income tax deduction.",
                    "Oklahoma has no estate or inheritance tax.",
                    "Custodial UTMA accounts are available at Oklahoma banks.",
                    "Oklahoma's oil and gas industry is a major employer — energy sector earnings and volatility are locally relevant.",
                    "Oklahoma has the highest Native American population of any state — tribal economic sovereignty and sovereign nation employment are important context.",
                    "Oklahoma City and Tulsa have significantly lower costs of living than national averages — housing affordability is a local advantage."
                ]
            )

        // ----------------------------------------------------------------
        // OREGON
        // ----------------------------------------------------------------
        case .oregon:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Oregon K-12 Social Sciences Standards: Financial Literacy)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and investing",
                    "Credit and debt",
                    "Oregon income tax (high top rate)",
                    "No state sales tax awareness",
                    "OregonSaves retirement program"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Oregon's SB 3 (2023) added future-planning graduation credits including a half-credit of personal financial education, first applying to the class of 2027. Oregon has no state sales tax but has high income tax rates. OregonSaves — the state's auto-IRA program for workers without employer retirement plans — is an important local context. Work permits (Employment Certificates) required for workers under 16.",
                aiCoachFacts: [
                    "Oregon has a graduated income tax from 4.75% to 9.9% — one of the highest top rates in the US.",
                    "Oregon has NO state sales tax — one of only five states without one.",
                    "Oregon's minimum wage adjusts every July — $15.05/hr standard and $16.30/hr in the Portland metro since July 2025, rising to $15.55 and $16.80 on July 1, 2026; check Oregon's BOLI site for the current figures.",
                    "Employment certificates are required for workers under 16 in Oregon.",
                    "OregonSaves is a state-run automatic IRA — employers with 10+ employees must offer it if they don't have a retirement plan.",
                    "Oregon has an estate tax on estates over $1 million — one of the lowest thresholds in the US.",
                    "Oregon replaced its old 529 deduction with a refundable state tax CREDIT for Oregon College Savings Plan contributions — a few hundred dollars at most, scaled by income.",
                    "Custodial UTMA accounts are widely available in Oregon.",
                    "Portland's housing and rental costs have surged significantly in the past decade.",
                    "Oregon's outdoor recreation economy (Nike HQ, Columbia Sportswear) and tech sector (Intel) provide diverse career contexts."
                ]
            )

        // ----------------------------------------------------------------
        // PENNSYLVANIA
        // ----------------------------------------------------------------
        case .pennsylvania:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (PA Academic Standards: Economics / Financial Literacy)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and banking",
                    "Credit",
                    "Pennsylvania income tax (flat 3.07%)",
                    "Insurance"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Pennsylvania's Act 35 of 2023 requires a standalone semester personal finance course for graduation, first applying to the class of 2030 (schools must offer it starting 2026-27). Pennsylvania has the unusual distinction of taxing retirement income (pensions and 401k distributions) for some recipients — unique among states. Work permits (Employment Certificates) required for workers under 18.",
                aiCoachFacts: [
                    "Pennsylvania has a flat 3.07% state income tax — one of the lowest flat rates in the US.",
                    "Pennsylvania's minimum wage is $7.25/hr (federal floor) — among the lowest statewide minimums in the Northeast.",
                    "Employment certificates (work permits) are required for ALL workers under 18 in Pennsylvania.",
                    "Pennsylvania has a 6% state sales tax plus local taxes; Philadelphia adds 2% (8% total); groceries are exempt.",
                    "Pennsylvania has an inheritance tax (not estate tax) — with rates from 0% (spouses) to 4.5% (children) to 15% (others).",
                    "Pennsylvania's 529 IP plan allows a state income tax deduction for contributions.",
                    "Custodial UTMA accounts are widely available in Pennsylvania.",
                    "Philadelphia and Pittsburgh have separate city wage taxes on top of state income tax.",
                    "Pennsylvania is home to major financial institutions, insurance companies, and pharmaceutical firms — relevant career context.",
                    "Pennsylvania's manufacturing and agricultural heritage means rural and urban financial literacy needs differ significantly."
                ]
            )

        // ----------------------------------------------------------------
        // RHODE ISLAND
        // ----------------------------------------------------------------
        case .rhodeIsland:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (RI Common Core of Learning: Financial Literacy)",
                requiredTopics: [
                    "Budgeting",
                    "Saving",
                    "Credit",
                    "Rhode Island income tax"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Rhode Island has no standalone PF graduation mandate as of 2025. PFL is embedded in social studies. Rhode Island has a graduated income tax and one of the smallest geographic footprints of any state. Work permits (Employment Certificates) required for workers under 16.",
                aiCoachFacts: [
                    "Rhode Island has a graduated income tax from 3.75% to 5.99%.",
                    "Rhode Island's minimum wage is $16.00/hr (since January 2026), scheduled to reach $17.00/hr in January 2027.",
                    "Employment certificates are required for workers under 16 in Rhode Island.",
                    "Rhode Island has a 7% state sales tax; groceries are exempt.",
                    "Rhode Island has an estate tax on estates over roughly $1.8 million (threshold indexed annually).",
                    "Rhode Island's CollegeBound Saver 529 plan allows a state tax deduction of up to $500 (single) or $1,000 (joint).",
                    "Custodial UTMA accounts are available at Rhode Island banks.",
                    "Rhode Island's tourism, healthcare (Lifespan, Care New England), and defense sectors drive employment.",
                    "Providence's cost of living is lower than Boston and New York but higher than most of the South and Midwest.",
                    "Rhode Island has some of the nation's strongest consumer protection laws — relevant for credit and lending literacy."
                ]
            )

        // ----------------------------------------------------------------
        // SOUTH CAROLINA
        // ----------------------------------------------------------------
        case .southCarolina:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (SC Personal Finance Standards, SC Code §59-29-170; strengthened 2020)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and investing",
                    "Credit and debt management",
                    "Banking",
                    "South Carolina income tax",
                    "Insurance",
                    "Filing taxes"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "South Carolina requires a standalone personal finance course for graduation under SC Code §59-29-170, strengthened in 2020. South Carolina's top income tax rate reached 6.0% in 2026, with further scheduled cuts. Work permits (Age Certificates) required for workers under 16.",
                aiCoachFacts: [
                    "South Carolina's income tax top rate is 6.0% as of 2026 (down from 6.2% in 2025), with further scheduled cuts.",
                    "South Carolina's minimum wage is $7.25/hr (federal floor).",
                    "Age Certificates (work permits) are required for workers under 16 in South Carolina.",
                    "South Carolina has a 6% state sales tax plus local taxes — total typically 7-9%.",
                    "South Carolina's Future Scholar 529 plan allows a state income tax deduction.",
                    "South Carolina has no estate or inheritance tax.",
                    "Custodial UTMA accounts are available at South Carolina banks.",
                    "South Carolina's manufacturing sector (BMW, Boeing, Michelin) provides strong teen employment prospects.",
                    "Tourism and hospitality are major SC industries — service and retail jobs are common for teens.",
                    "South Carolina's coastal real estate market has appreciated significantly — housing literacy is increasingly important."
                ]
            )

        // ----------------------------------------------------------------
        // SOUTH DAKOTA
        // ----------------------------------------------------------------
        case .southDakota:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (SD Content Standards: Social Studies / Economics)",
                requiredTopics: [
                    "Budgeting",
                    "Saving",
                    "Credit",
                    "No state income tax awareness"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "South Dakota has no standalone PF graduation mandate as of 2025. PFL is embedded in social studies. South Dakota has no state income tax and is known as a tax haven for trusts and financial instruments. No formal work permit required.",
                aiCoachFacts: [
                    "South Dakota has NO state income tax — one of nine states without it.",
                    "South Dakota has NO estate or inheritance tax — making it a popular location for trust administration.",
                    "South Dakota's minimum wage is indexed to inflation each January — $11.85/hr in 2026; check the state labor site for the current figure.",
                    "No formal work permit is required in South Dakota — employers verify age via documentation.",
                    "South Dakota has a 4.2% state sales tax; many common goods are subject to it.",
                    "South Dakota's CollegeAccess 529 plan is available, though no state tax deduction applies since there's no income tax.",
                    "Custodial UTMA accounts are widely used in South Dakota — it's a common state for UTMA trust administration.",
                    "South Dakota's permissive trust laws attract billions in wealth management assets — relevant for advanced finance education.",
                    "South Dakota's economy is driven by agriculture, healthcare, and financial services.",
                    "Mount Rushmore tourism and the Sturgis Motorcycle Rally are significant seasonal economic events — temporary employment opportunities."
                ]
            )

        // ----------------------------------------------------------------
        // TENNESSEE
        // ----------------------------------------------------------------
        case .tennessee:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (Tennessee Personal Finance Standards, TCA §49-6-1027)",
                requiredTopics: [
                    "Earning income — no TN state income tax on wages",
                    "Budgeting",
                    "Saving and investing",
                    "Credit and debt",
                    "Banking and financial products",
                    "Insurance",
                    "Filing federal tax returns",
                    "Consumer rights in Tennessee"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Tennessee requires personal finance as a graduation requirement under TCA §49-6-1027. Tennessee has no state income tax on wages (the Hall income tax on investment income was fully eliminated in 2021). The state has one of the highest combined sales tax rates in the nation. Work permits required for workers under 18.",
                aiCoachFacts: [
                    "Tennessee has NO state income tax on wages — the Hall income tax on dividends and interest was fully eliminated in 2021.",
                    "Tennessee's minimum wage is $7.25/hr (federal floor).",
                    "Work permits are required for ALL workers under 18 in Tennessee.",
                    "Tennessee has a 7% state sales tax plus local taxes — combined rates of up to 9.75%, among the highest in the US.",
                    "Tennessee has no estate or inheritance tax.",
                    "Tennessee's TNStars 529 plan allows a state income tax deduction — but since there's no income tax, the main benefit is earnings growth.",
                    "Custodial UTMA accounts are widely available at Tennessee banks.",
                    "Nashville's booming economy (healthcare IT, entertainment, hospitality) provides diverse teen employment.",
                    "Tennessee's high sales tax is effectively regressive — spending and consumption budgeting are especially important.",
                    "Tennessee's music and entertainment industry (Nashville) provides unique career paths — self-employment and 1099 income literacy is relevant."
                ]
            )

        // ----------------------------------------------------------------
        // TEXAS
        // ----------------------------------------------------------------
        case .texas:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (Texas Essential Knowledge and Skills (TEKS): Personal Financial Literacy, TEC §28.002(a))",
                requiredTopics: [
                    "Earning income — wages, paycheck deductions, no TX income tax",
                    "Budgeting and financial planning",
                    "Saving and emergency funds",
                    "Banking — checking, savings, direct deposit",
                    "Credit scores and credit cards",
                    "Debt — student loans, auto loans, mortgages",
                    "Investing — stocks, bonds, 401(k), IRAs",
                    "Insurance — health, auto, renters, life",
                    "Taxes — federal only (no TX state income tax)",
                    "Consumer rights in Texas",
                    "Entrepreneurship and self-employment",
                    "Paycheck calculation — FICA, federal withholding"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Texas has embedded Personal Financial Literacy within its TEKS graduation requirements for economics since 2010, covering grades 9-12. Every economics course in TX must include specific PFL TEKS. Texas has no state income tax. No formal work permit required — federal FLSA age certificate documentation rules apply. Texas teens under 14 working in entertainment may get special certificates.",
                aiCoachFacts: [
                    "Texas has NO state income tax — residents keep every dollar earned from their paycheck beyond federal taxes.",
                    "Texas's minimum wage is $7.25/hr (federal floor) — one of the lowest in the South.",
                    "No formal work permit is required in Texas — federal FLSA rules apply; employers keep age documentation on file.",
                    "Texas has a 6.25% state sales tax plus local taxes — total up to 8.25% in most cities.",
                    "Texas has no estate or inheritance tax.",
                    "Texas's LoneStar 529 plan (managed by Orion) is available but offers no state income tax deduction (no state income tax to deduct from).",
                    "Texas property taxes are among the highest in the US — often 1.5-2.5% of home value annually.",
                    "Texas's energy sector (oil, gas, wind) provides high-wage jobs — commodity price awareness is locally relevant.",
                    "Texas teens can open custodial UTMA accounts and youth checking accounts at most banks.",
                    "Texas's rapid population growth (Austin, Dallas, Houston) has driven housing prices up sharply — renting vs. buying literacy is critical."
                ]
            )

        // ----------------------------------------------------------------
        // UTAH
        // ----------------------------------------------------------------
        case .utah:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (Utah Personal Finance Core Standards, UCA §53G-4-403; Jump$tart compatible)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting and financial planning",
                    "Saving and emergency funds",
                    "Investing — stocks, bonds, index funds, retirement",
                    "Credit and debt management",
                    "Banking",
                    "Utah income tax (flat 4.5%)",
                    "Insurance",
                    "Filing taxes — federal and state",
                    "Consumer protection"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Utah has had a standalone personal finance graduation requirement since 2004 — one of the oldest state mandates in the country. Utah's curriculum is well-regarded and is aligned with AFNCE/Jump$tart standards. Utah's flat 4.5% income tax (trimmed repeatedly in recent years) simplifies tax calculations. No formal work permit required in Utah.",
                aiCoachFacts: [
                    "Utah has a flat 4.5% state income tax (cut from 4.65% in recent years) — a simple structure to teach teens.",
                    "Utah's minimum wage is $7.25/hr (federal floor).",
                    "No formal work permit is required in Utah — employers use federal age documentation.",
                    "Utah has a 4.85% state sales tax plus local taxes — total is typically 6.75-8.7%.",
                    "Utah has no estate or inheritance tax.",
                    "Utah's my529 plan (formerly UESP) is consistently ranked among the best 529 plans in the US — it's a national plan open to all states.",
                    "Custodial UTMA accounts are widely available at Utah banks.",
                    "Utah's booming tech economy (Silicon Slopes: Adobe, Qualtrics, Pluralsight) provides strong STEM career context.",
                    "Utah has the highest birth rate in the US — family financial planning and multi-child budgeting are especially relevant.",
                    "Utah's outdoor recreation economy and ski industry provide significant seasonal teen employment."
                ]
            )

        // ----------------------------------------------------------------
        // VERMONT
        // ----------------------------------------------------------------
        case .vermont:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Vermont Learning Standards: Social Studies / Economics)",
                requiredTopics: [
                    "Budgeting",
                    "Saving",
                    "Credit",
                    "Vermont income tax (progressive, relatively high)"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Vermont has no standalone PF graduation mandate as of 2025. PFL is embedded in social studies standards. Vermont has a progressive income tax with a top rate of 8.75%. Work permits (Employment Certificates) required for workers under 16.",
                aiCoachFacts: [
                    "Vermont has a graduated income tax from 3.35% to 8.75%.",
                    "Vermont's minimum wage is indexed annually to inflation — $14.42/hr in 2026; check Vermont's labor site for the current figure.",
                    "Employment certificates are required for workers under 16 in Vermont.",
                    "Vermont has a 6% state sales tax; groceries and clothing are exempt.",
                    "Vermont has an estate tax on estates over $5 million.",
                    "Vermont's VHEIP 529 plan offers a state income tax credit of 10% on contributions up to $2,500 — a credit, not just a deduction.",
                    "Custodial UTMA accounts are available at Vermont banks.",
                    "Vermont's small population means a high reliance on small businesses — entrepreneurship literacy is especially relevant.",
                    "Vermont's ski, dairy, and craft beverage (Ben & Jerry's, Cabot) industries provide teen employment.",
                    "Vermont has aggressive climate-related energy policies — energy costs (heating oil in winter) are a major household budget item."
                ]
            )

        // ----------------------------------------------------------------
        // VIRGINIA
        // ----------------------------------------------------------------
        case .virginia:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "State-specific (Virginia Personal Finance Standards, Code of Virginia §22.1-200.03; 2022 standalone mandate)",
                requiredTopics: [
                    "Earning income — wages, salary, self-employment, gig economy",
                    "Virginia state income tax",
                    "Budgeting and spending plans",
                    "Saving and emergency funds",
                    "Banking — checking, savings, FDIC, credit unions",
                    "Credit scores and credit reports (VA consumer rights)",
                    "Debt management — credit cards, auto loans, student loans",
                    "Investing — stocks, bonds, index funds, 401(k), Roth IRA",
                    "Insurance — health, auto, renters, life",
                    "Taxes — federal and Virginia state, filing W-2/1099",
                    "Renting vs. buying housing in Virginia",
                    "Consumer protection — Virginia Consumer Protection Act",
                    "Retirement planning — Social Security, IRAs",
                    "Fraud, identity theft, and phishing prevention"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Virginia enacted landmark legislation in 2022 (HB 827/SB 514) making personal finance a standalone one-semester graduation requirement, beginning with the class of 2028. Virginia's curriculum was nationally recognized as a model for rigor and comprehensiveness. Virginia has a graduated income tax up to 5.75%. No formal work permit required in Virginia — employers verify age.",
                aiCoachFacts: [
                    "Virginia has a graduated income tax from 2% to 5.75%.",
                    "Virginia's minimum wage is indexed to inflation each year ($12.77/hr in 2026) — a scheduled jump to $13.50 was vetoed in 2024, so CPI indexing applies instead.",
                    "No formal work permit is required in Virginia — employers must verify minors' ages via documentation.",
                    "Virginia has a 4.3% state sales tax plus local taxes — typical combined rate is 5.3% (6% in some localities).",
                    "Virginia has no estate or inheritance tax (estate tax was repealed in 2007).",
                    "Virginia529 (VA529) plan is consistently ranked among the best 529 plans in the US — contributions are state tax deductible.",
                    "Custodial UTMA accounts are widely available at Virginia banks.",
                    "Northern Virginia (NoVA) is home to major defense contractors, federal agencies, and the tech sector — Amazon HQ2 is in Arlington.",
                    "Virginia's workforce diversity means teens should understand different income types (W-2, 1099, contractor) from early on.",
                    "Virginia's Dependent Care Expenses Credit and other state tax credits are worth knowing for families with working teens."
                ]
            )

        // ----------------------------------------------------------------
        // WASHINGTON
        // ----------------------------------------------------------------
        case .washington:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Washington State Learning Standards: Social Studies / PFL)",
                requiredTopics: [
                    "Earning income — no WA income tax on wages",
                    "Budgeting in a high-cost region",
                    "Saving and investing",
                    "Credit and debt",
                    "Washington capital gains tax (7% on large gains, enacted 2021)",
                    "Insurance",
                    "WA Cares Fund (long-term care insurance)"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 20,
                curriculumNotes: "Washington has no standalone PF graduation mandate as of 2025. SB 5720 (2021) encouraged development of financial literacy instruction. Washington has no general state income tax but enacted a 7% capital gains tax in 2021 (upheld by WA Supreme Court in 2023). School-year work limit is 20 hours/week for under-16 — more permissive than federal 18-hr guideline. Work permits (Minor Work Permit) required for workers under 18.",
                aiCoachFacts: [
                    "Washington has NO state income tax on wages, but levies a 7% capital gains tax on annual gains above an inflation-indexed threshold (roughly $270,000-$280,000), plus an extra 2.9% on gains over $1 million (added in 2025).",
                    "Washington's minimum wage is $17.13/hr (2026) — the highest statewide minimum in the US, indexed annually.",
                    "Minor Work Permits are required for ALL workers under 18 in Washington.",
                    "Washington has a 6.5% state sales tax plus local taxes — Seattle total is 10.25%.",
                    "Washington's estate tax applies above a $3 million exclusion (raised in July 2025), with rates that now reach up to 35% on the largest estates.",
                    "Washington's GET (Guaranteed Education Tuition) plan is a unique prepaid 529 program — units purchased now cover future UW tuition.",
                    "Custodial UTMA accounts are widely available at Washington banks.",
                    "Seattle's tech sector (Amazon, Microsoft, Starbucks HQ) means high-wage career context is locally prominent.",
                    "Washington's WA Cares Fund deducts 0.58% of wages for long-term care insurance — teens earning wages contribute to it.",
                    "Seattle's high cost of living (housing, transportation) makes budgeting and rent-vs-buy analysis especially critical."
                ]
            )

        // ----------------------------------------------------------------
        // WEST VIRGINIA
        // ----------------------------------------------------------------
        case .westVirginia:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (WV College- and Career-Readiness Standards: Economics / PFL)",
                requiredTopics: [
                    "Budgeting",
                    "Saving",
                    "Credit basics",
                    "West Virginia income tax"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "West Virginia's HB 3113 (2023) requires a personal finance course for high school graduation, first applying to the class of 2028 (the State Board adopted a full-credit course). West Virginia is reducing its income tax aggressively — targeting a near-zero rate over several years via HB 2526 (2023). Work permits required for workers under 16.",
                aiCoachFacts: [
                    "West Virginia is in the process of dramatically reducing its income tax — the top rate has dropped from 6.5% (2022) to 4.82% (2025, unchanged for 2026), with further trigger-based cuts planned.",
                    "West Virginia's minimum wage is $8.75/hr — slightly above the federal floor.",
                    "Work permits are required for workers under 16 in West Virginia.",
                    "West Virginia has a 6% state sales tax plus municipal taxes.",
                    "West Virginia's SMART529 plan allows a state income tax deduction for contributions.",
                    "West Virginia has no estate or inheritance tax.",
                    "Custodial UTMA accounts are available at West Virginia banks.",
                    "West Virginia's economy historically depended on coal mining, which is declining — economic transition and career planning are important.",
                    "West Virginia has significant Appalachian Community-based financial challenges — access to banking and credit is limited in some rural areas.",
                    "West Virginia has the Promise Scholarship — a merit-based award for college attendance at WV institutions."
                ]
            )

        // ----------------------------------------------------------------
        // WISCONSIN
        // ----------------------------------------------------------------
        case .wisconsin:
            return StatePFLProfile(
                pflMandatory: true,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Wisconsin Standards for Social Studies: Personal Financial Literacy)",
                requiredTopics: [
                    "Earning income",
                    "Budgeting",
                    "Saving and investing",
                    "Credit and debt",
                    "Wisconsin income tax",
                    "Insurance"
                ],
                teenWorkPermitRequired: true,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Wisconsin's 2023 Act 60 (signed December 2023) requires a half-credit personal finance course for graduation, first applying to the class of 2028. Wisconsin has one of the more complex income tax structures in the Midwest with four brackets. Work permits (Work Permits for Minors) required for workers under 16.",
                aiCoachFacts: [
                    "Wisconsin has a graduated income tax from 3.5% to 7.65% across four brackets.",
                    "Wisconsin's minimum wage is $7.25/hr (federal floor).",
                    "Work Permits are required for workers under 16 in Wisconsin.",
                    "Wisconsin has a 5% state sales tax plus local taxes — grocery food is taxed at the full rate.",
                    "Wisconsin has no estate or inheritance tax.",
                    "Wisconsin's Edvest 529 plan allows a state income tax deduction per beneficiary, with the cap indexed annually — check the current year's limit.",
                    "Custodial UTMA accounts are widely available at Wisconsin banks.",
                    "Wisconsin's dairy, manufacturing, and tourism industries provide strong teen employment opportunities.",
                    "Wisconsin has the 'Wisconsin First-Dollar Credit' — a property tax relief credit that appears on homeowner property tax bills.",
                    "Madison's tech and healthcare economy contrasts with Milwaukee's manufacturing heritage — regional career context varies."
                ]
            )

        // ----------------------------------------------------------------
        // WYOMING
        // ----------------------------------------------------------------
        case .wyoming:
            return StatePFLProfile(
                pflMandatory: false,
                pflGrades: "9-12",
                pflFramework: "Jump$tart aligned (Wyoming Content and Performance Standards: Social Studies)",
                requiredTopics: [
                    "Budgeting",
                    "Saving",
                    "Credit basics",
                    "No state income tax awareness",
                    "Wyoming mineral royalties and severance taxes"
                ],
                teenWorkPermitRequired: false,
                minWorkAge: 14,
                schoolDayHoursLimit: 3,
                weeklyHoursLimitSchoolYear: 18,
                curriculumNotes: "Wyoming has no standalone PF graduation mandate as of 2025. PFL is embedded in social studies standards. Wyoming has no state income tax and funds government primarily through mineral severance taxes on oil, coal, and natural gas extraction. No formal work permit required in Wyoming.",
                aiCoachFacts: [
                    "Wyoming has NO state income tax — one of nine states without one.",
                    "Wyoming also has NO estate or inheritance tax.",
                    "Wyoming's minimum wage is $5.15/hr (below the federal floor — federal $7.25/hr applies to most workers).",
                    "No formal work permit is required in Wyoming — employers verify age via documentation.",
                    "Wyoming has a 4% state sales tax plus local taxes.",
                    "Wyoming's College Achievement Plan (WY529) is available but offers no state tax deduction since there's no state income tax.",
                    "Custodial UTMA accounts are used in Wyoming — it has permissive trust laws similar to South Dakota.",
                    "Wyoming's economy is driven by mineral extraction (oil, coal, trona/soda ash) — commodity prices directly affect state revenues and employment.",
                    "Wyoming has no corporate income tax, making it a popular state for business formation.",
                    "Wyoming's low population and vast geography mean many residents face high transportation costs and limited access to financial services."
                ]
            )
        }
    }
    // swiftlint:enable function_body_length

    // MARK: - Convenience Accessors

    /// True if a standalone personal finance course is a graduation requirement
    var pflMandatory: Bool { pflProfile.pflMandatory }

    /// Grade range for PFL instruction
    var pflGrades: String { pflProfile.pflGrades }

    /// Curriculum standards framework name
    var pflFramework: String { pflProfile.pflFramework }

    /// List of mandated / strongly emphasized PFL topics
    var requiredTopics: [String] { pflProfile.requiredTopics }

    /// Whether a work permit / employment certificate is needed for minor workers
    var teenWorkPermitRequired: Bool { pflProfile.teenWorkPermitRequired }

    /// Minimum age for most non-agricultural employment
    var minWorkAge: Int { pflProfile.minWorkAge }

    /// Max hours allowed on school days for workers under 16
    var schoolDayHoursLimit: Double { pflProfile.schoolDayHoursLimit }

    /// Max hours per week during the school year for workers under 16
    var weeklyHoursLimitSchoolYear: Double { pflProfile.weeklyHoursLimitSchoolYear }

    /// Important state-specific curriculum or policy context
    var curriculumNotes: String { pflProfile.curriculumNotes }

    /// Top financial facts for the AI coach to reference when personalizing lessons
    var aiCoachFacts: [String] { pflProfile.aiCoachFacts }
}

// MARK: - Aggregate Queries

extension USState {

    /// All states where a standalone personal finance course is a graduation requirement
    static var mandatoryPFLStates: [USState] {
        USState.allCases.filter { $0.pflMandatory }
    }

    /// States where a work permit / employment certificate is required for teen workers
    static var workPermitRequiredStates: [USState] {
        USState.allCases.filter { $0.teenWorkPermitRequired }
    }

    /// States with no state income tax (complements existing `hasStateIncomeTax`)
    static var noIncomeTaxStates: [USState] {
        USState.allCases.filter { !$0.hasStateIncomeTax }
    }

    /// A formatted summary string for display in the AI coach context panel
    var aiCoachContextSummary: String {
        let topFact = aiCoachFacts.first ?? "No specific data available."
        let mandateStatus = pflMandatory ? "Required (standalone course)" : "Embedded in economics / not mandated"
        return """
        \(displayName) (\(abbreviation)) — PFL: \(mandateStatus)
        Min wage: $\(String(format: "%.2f", minimumWage))/hr | Income tax: \(hasStateIncomeTax ? "Yes" : "No")
        Work permit required: \(teenWorkPermitRequired ? "Yes" : "No") | Min work age: \(minWorkAge)
        School-year hrs/week limit (under 16): \(Int(weeklyHoursLimitSchoolYear)) hrs
        Top fact: \(topFact)
        """
    }
}
