//
//  JumpStartStandards.swift
//  ecily
//
//  Standards mapping for the Ecily curriculum, organized around the
//  Jump$tart Coalition's six-topic personal finance framework as published
//  in the older (2015) National Standards taxonomy — Spending and Saving as
//  a single combined domain, and Financial Decision Making as its own
//  domain. This is NOT the 4th-edition structure (which reorganized the
//  topic areas); competency statements below are paraphrases written for
//  Ecily, not verbatim Jump$tart text.
//
//  PURPOSE
//  -------
//  This file is the single source of truth for curriculum compliance.
//  It does NOT claim official Jump$tart certification. It uses the publicly
//  available Jump$tart standards as the non-negotiable curriculum floor,
//  while Ecily personalizes the PATH to reach those standards.
//
//  DESIGN PRINCIPLE — "Fixed Destinations, Flexible Roads"
//  -------------------------------------------------------
//  Every student must cover every standard (the destination).
//  The lesson sequence, examples, difficulty tier, and pacing
//  adapt to the individual (the road). The `invariantConcepts`
//  array on each standard marks content that CANNOT be skipped
//  regardless of personalization. The `variableAspects` array
//  marks what the AI coach may swap or reorder.
//
//  NUMBERING CONVENTION
//  --------------------
//  Jump$tart uses a "Topic.Standard" scheme, e.g. "EI.1" means
//  Earning Income, Standard 1. Within this file we also attach
//  grade-band identifiers ("12-EI-1") to make 12th-grade (grades
//  9-12) performance indicators explicit, which is the relevant
//  band for teens aged 13-18.
//
//  HOW THE APP USES THIS FILE
//  --------------------------
//  1. StandardTracker.swift reads `JumpStartStandards.allStandards`
//     and cross-references `EcilyUser.completedLessons`.
//  2. The AI coach reads `liveStandards(for:)` to know which
//     standards are currently "active" in a student's life.
//  3. ComplianceReport generates a coverage matrix from
//     `coverageMatrix(for:)`.

import Foundation

// ---------------------------------------------------------------------------
// MARK: - Topic Area (the 6 Jump$tart domains)
// ---------------------------------------------------------------------------

enum JSTopicArea: String, CaseIterable, Codable {
    case earningIncome       = "Earning Income"
    case spendingAndSaving   = "Spending and Saving"
    case creditAndDebt       = "Credit and Debt"
    case investing           = "Investing"
    case managingRisk        = "Managing Risk"
    case financialDecisionMaking = "Financial Decision Making"

    var shortCode: String {
        switch self {
        case .earningIncome:           return "EI"
        case .spendingAndSaving:       return "SS"
        case .creditAndDebt:           return "CD"
        case .investing:               return "IV"
        case .managingRisk:            return "MR"
        case .financialDecisionMaking: return "FDM"
        }
    }

    var ecilyWorlds: [String] {
        switch self {
        case .earningIncome:           return ["tax_town", "first_job", "adulting_basics"]
        case .spendingAndSaving:       return ["budget_city", "money_mindset"]
        case .creditAndDebt:           return ["credit_city", "adulting_basics"]
        case .investing:               return ["wall_street", "crypto_zone", "real_estate"]
        case .managingRisk:            return ["insurance_risk", "real_estate", "crypto_zone"]
        case .financialDecisionMaking: return ["money_mindset", "budget_city"]
        }
    }
}

// ---------------------------------------------------------------------------
// MARK: - Mastery Level for a Standard
// ---------------------------------------------------------------------------

enum JSMasteryLevel: String, Codable, Comparable {
    case notStarted    = "Not Started"
    case introduced    = "Introduced"       // student has seen the concept
    case developing    = "Developing"       // completed core lesson(s)
    case proficient    = "Proficient"       // passed scenario quiz at 80%+
    case mastered      = "Mastered"         // all covering lessons done + 90%+ assessment
                                            // (challenge lesson where the world ships one,
                                            //  quiz average otherwise — see JSStandardTracker)

    // Comparable support so views can sort
    private var rank: Int {
        switch self {
        case .notStarted:  return 0
        case .introduced:  return 1
        case .developing:  return 2
        case .proficient:  return 3
        case .mastered:    return 4
        }
    }
    static func < (lhs: JSMasteryLevel, rhs: JSMasteryLevel) -> Bool {
        lhs.rank < rhs.rank
    }
}

// ---------------------------------------------------------------------------
// MARK: - Assessment Type (Jump$tart recommended verification methods)
// ---------------------------------------------------------------------------

enum JSAssessmentType: String, Codable {
    /// Multiple-choice quiz covering factual knowledge
    case knowledgeQuiz      = "Knowledge Quiz"
    /// Student must complete a realistic scenario (e.g., file a mock return)
    case scenarioBased      = "Scenario-Based"
    /// Student produces a tangible artifact (budget, resume, portfolio)
    case productionTask     = "Production Task"
    /// Interactive simulation with pass/fail threshold
    case simulation         = "Simulation"
    /// Reflection prompt — student explains concept in own words
    case reflection         = "Reflection"
}

// ---------------------------------------------------------------------------
// MARK: - A Single Jump$tart Standard
// ---------------------------------------------------------------------------

struct JSStandard: Identifiable, Codable, Equatable, Hashable {
    static func == (lhs: JSStandard, rhs: JSStandard) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    // -- Identity --
    /// Unique code, e.g. "EI-1" or "FDM-3"
    let id: String
    /// Human-readable standard number for reports, e.g. "12-EI-1"
    let gradeCode: String
    let topicArea: JSTopicArea

    // -- Content --
    /// The competency statement (paraphrased from the Jump$tart six-topic framework)
    let competencyStatement: String
    /// Performance indicators specific to grades 9-12
    let performanceIndicators: [String]
    /// Knowledge and skills the student should demonstrate at completion
    let knowledgeAndSkills: [String]

    // -- Fixed Destinations, Flexible Roads --
    /// Core concepts that CANNOT be omitted regardless of personalization
    let invariantConcepts: [String]
    /// Aspects the AI coach may adapt: examples, sequence, complexity tier
    let variableAspects: [String]

    // -- Curriculum Mapping --
    /// Ecily lesson IDs that contribute to covering this standard
    let coveringLessonIDs: [String]
    /// Primary Ecily world(s) for this standard
    let primaryWorldIDs: [String]
    /// Assessment types Jump$tart recommends to verify mastery
    let recommendedAssessments: [JSAssessmentType]

    // -- Compliance --
    /// Whether this standard has a direct, explicit lesson in the app
    var hasDirectLesson: Bool { !coveringLessonIDs.isEmpty }
    /// Whether this standard requires a gap lesson to be created
    var requiresNewLesson: Bool
    /// Brief description of what the gap lesson would need to cover
    let gapDescription: String?
}

// ---------------------------------------------------------------------------
// MARK: - Student Standard Progress Record
// ---------------------------------------------------------------------------

struct JSStudentProgress: Codable {
    let standardID: String
    var masteryLevel: JSMasteryLevel
    var completedLessonIDs: [String]
    var lastAssessmentScore: Double?    // 0.0 – 1.0
    var assessmentType: JSAssessmentType?
    var completedAt: Date?

    var isSatisfied: Bool {
        masteryLevel >= .proficient
    }
}

// ---------------------------------------------------------------------------
// MARK: - Compliance Report
// ---------------------------------------------------------------------------

struct JSComplianceReport {
    let generatedAt: Date
    let studentName: String
    let totalStandards: Int
    let satisfiedStandards: Int
    let progressByTopic: [JSTopicArea: [JSStudentProgress]]

    var completionPercent: Double {
        guard totalStandards > 0 else { return 0 }
        return Double(satisfiedStandards) / Double(totalStandards) * 100
    }

    var unsatisfiedStandards: [JSStandard] {
        JumpStartStandards.allStandards.filter { standard in
            let progress = progressByTopic[standard.topicArea]?
                .first(where: { $0.standardID == standard.id })
            return progress?.isSatisfied != true
        }
    }
}

// ---------------------------------------------------------------------------
// MARK: - The Full Standard Catalogue
// ---------------------------------------------------------------------------

enum JumpStartStandards {

    // -----------------------------------------------------------------------
    // MARK: All 32 standards across 6 topic areas
    //
    // Sources:
    //   Jump$tart Coalition, "National Standards in K-12 Personal Finance
    //   Education." www.jumpstart.org/resources/standards/
    //
    //   Organized using the six-topic taxonomy of the 2015 edition
    //   (Spending and Saving combined; Financial Decision Making as a
    //   domain). Statements are Ecily paraphrases, not verbatim text.
    //   Performance indicators below are for the Grades 9-12 band.
    // -----------------------------------------------------------------------

    static let allStandards: [JSStandard] = [

        // ===================================================================
        // TOPIC 1 — EARNING INCOME (EI)   5 standards
        // ===================================================================

        JSStandard(
            id: "EI-1",
            gradeCode: "12-EI-1",
            topicArea: .earningIncome,
            competencyStatement: "Identify sources of income and understand that earned income is the primary source of income for most people.",
            performanceIndicators: [
                "Differentiate between earned income (wages, salaries, tips, commissions) and unearned income (interest, dividends, rent, capital gains, transfer payments).",
                "Explain how educational attainment, career choices, and skill development affect lifetime income.",
                "Identify the impact of career choice on income potential over a lifetime.",
                "Analyze the relationship between education, training, and career income levels."
            ],
            knowledgeAndSkills: [
                "Distinguish earned income from unearned income",
                "Explain why income varies across occupations",
                "Connect education and training choices to earning potential",
                "Identify non-wage benefits as components of total compensation"
            ],
            invariantConcepts: [
                "Earned vs. unearned income distinction",
                "Connection between education/skill and earning power",
                "Multiple income stream concept"
            ],
            variableAspects: [
                "Real-world occupation examples (tailor to student's stated interests)",
                "Complexity of income type breakdowns",
                "Order of introduction within the lesson"
            ],
            coveringLessonIDs: ["fj_01", "fj_05", "fj_06"],
            primaryWorldIDs: ["first_job"],
            recommendedAssessments: [.knowledgeQuiz, .reflection],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "EI-2",
            gradeCode: "12-EI-2",
            topicArea: .earningIncome,
            competencyStatement: "Explain how taxes and other deductions affect take-home pay, and how to interpret a pay stub.",
            performanceIndicators: [
                "Identify the information found on a pay stub and explain what each deduction represents.",
                "Calculate gross pay, net pay, and the effect of voluntary deductions (e.g., 401k, health insurance).",
                "Describe how federal and state income tax withholding is determined.",
                "Explain the purpose of FICA (Social Security and Medicare) taxes."
            ],
            knowledgeAndSkills: [
                "Read and interpret a real pay stub",
                "Calculate net pay given gross wages and standard deductions",
                "Distinguish mandatory from voluntary payroll deductions",
                "Explain why FICA taxes exist and who pays them"
            ],
            invariantConcepts: [
                "Gross pay vs. net pay",
                "FICA taxes (Social Security 6.2%, Medicare 1.45%)",
                "Federal/state income tax withholding via W-4",
                "Voluntary deductions reduce taxable income"
            ],
            variableAspects: [
                "Specific state tax rates shown (auto-personalized by user's state)",
                "Complexity of deduction list shown",
                "Paycheck scenario amounts (scaled to user's stated income situation)"
            ],
            coveringLessonIDs: ["fj_03", "tt_02", "tt_04"],
            primaryWorldIDs: ["first_job", "tax_town"],
            recommendedAssessments: [.simulation, .productionTask],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "EI-3",
            gradeCode: "12-EI-3",
            topicArea: .earningIncome,
            competencyStatement: "Explain the relationship between education, training, career, and income.",
            performanceIndicators: [
                "Compare the lifetime earnings of workers with different levels of education.",
                "Evaluate the costs and benefits of post-secondary education options (4-year, community college, trade school, certification).",
                "Explain how career planning, mentorship, and professional development affect income trajectory.",
                "Analyze the return on investment of different post-secondary pathways."
            ],
            knowledgeAndSkills: [
                "Use data to compare earnings across education levels",
                "Calculate ROI for a given educational investment",
                "Identify non-degree pathways to high income",
                "Connect career planning to income goals"
            ],
            invariantConcepts: [
                "Education-to-income relationship",
                "ROI concept applied to education",
                "Trade school and certification as viable high-income paths"
            ],
            variableAspects: [
                "Career examples shown (personalized to user's stated interests)",
                "Depth of ROI calculation required",
                "Post-secondary options emphasized"
            ],
            coveringLessonIDs: ["fj_01", "fj_02", "ab_05"],
            primaryWorldIDs: ["first_job", "adulting_basics"],
            recommendedAssessments: [.scenarioBased, .reflection],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "EI-4",
            gradeCode: "12-EI-4",
            topicArea: .earningIncome,
            competencyStatement: "Describe the basics of self-employment and its tax implications.",
            performanceIndicators: [
                "Differentiate between employee and independent contractor (1099) status.",
                "Explain self-employment tax and why self-employed workers pay more FICA.",
                "Identify basic business record-keeping requirements for self-employed individuals.",
                "Describe quarterly estimated tax obligations for self-employed workers."
            ],
            knowledgeAndSkills: [
                "Distinguish W-2 employment from 1099 self-employment",
                "Explain the 15.3% self-employment tax",
                "Know that estimated quarterly taxes are required",
                "Identify deductible business expenses"
            ],
            invariantConcepts: [
                "Self-employment tax (15.3% vs employee 7.65%)",
                "W-2 vs 1099 distinction",
                "Quarterly estimated taxes (Form 1040-ES)",
                "Basic deductible business expense categories"
            ],
            variableAspects: [
                "Types of side hustles used as examples",
                "Depth of expense tracking instruction",
                "Whether LLC vs sole proprietor is introduced"
            ],
            coveringLessonIDs: ["fj_05", "fj_07"],
            primaryWorldIDs: ["first_job"],
            recommendedAssessments: [.scenarioBased, .knowledgeQuiz],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "EI-5",
            gradeCode: "12-EI-5",
            topicArea: .earningIncome,
            competencyStatement: "Explain how workers can improve their human capital to increase income.",
            performanceIndicators: [
                "Define human capital and explain how it is built through education, experience, and training.",
                "Identify ways to increase earning potential through skill development and certifications.",
                "Describe the role of networking, mentorship, and professional development.",
                "Explain the concept of opportunity cost as it relates to time invested in skill development."
            ],
            knowledgeAndSkills: [
                "Define human capital",
                "Identify specific skills that command wage premiums",
                "Explain how networking increases income",
                "Apply opportunity cost to time-investment decisions"
            ],
            invariantConcepts: [
                "Human capital definition",
                "Skill acquisition as investment",
                "Opportunity cost of time"
            ],
            variableAspects: [
                "Which skills are highlighted (adapt to user interests)",
                "Networking examples relevant to teen's context",
                "Depth of opportunity cost analysis"
            ],
            coveringLessonIDs: ["fj_02", "fj_06", "bc_06"],
            primaryWorldIDs: ["first_job"],
            recommendedAssessments: [.reflection, .productionTask],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        // ===================================================================
        // TOPIC 2 — SPENDING AND SAVING (SS)   6 standards
        // ===================================================================

        JSStandard(
            id: "SS-1",
            gradeCode: "12-SS-1",
            topicArea: .spendingAndSaving,
            competencyStatement: "Develop and implement a budget that allocates income for spending, saving, and sharing.",
            performanceIndicators: [
                "Create a personal budget using net income and categorize expenses.",
                "Apply a budgeting framework (e.g., 50/30/20, envelope, zero-based) to a realistic income scenario.",
                "Identify strategies to align spending with stated values and goals.",
                "Adjust a budget when income or expenses change."
            ],
            knowledgeAndSkills: [
                "Build a complete monthly budget from income to surplus/deficit",
                "Apply and explain the 50/30/20 rule",
                "Distinguish fixed from variable expenses",
                "Adjust a budget in response to changed circumstances"
            ],
            invariantConcepts: [
                "Net income as the starting point for any budget",
                "Spending categories (needs vs. wants)",
                "Surplus and deficit outcomes",
                "Budgeting as an iterative, ongoing process"
            ],
            variableAspects: [
                "Dollar amounts used in examples (scale to user's income situation)",
                "Which budgeting framework is introduced first",
                "Interactive vs. conceptual lesson format"
            ],
            coveringLessonIDs: ["bc_01", "bc_02", "bc_03", "bc_08"],
            primaryWorldIDs: ["budget_city"],
            recommendedAssessments: [.productionTask, .simulation],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "SS-2",
            gradeCode: "12-SS-2",
            topicArea: .spendingAndSaving,
            competencyStatement: "Explain how saving now creates future financial security and enables goals.",
            performanceIndicators: [
                "Explain the concept of pay-yourself-first and automated saving.",
                "Calculate the future value of regular savings using compound interest.",
                "Identify the role of an emergency fund in financial stability.",
                "Describe how savings goals influence spending decisions."
            ],
            knowledgeAndSkills: [
                "Calculate future value using compound interest formula",
                "Set up a pay-yourself-first savings system",
                "Determine an appropriate emergency fund target amount",
                "Connect specific goals to specific savings amounts and timelines"
            ],
            invariantConcepts: [
                "Pay-yourself-first principle",
                "Compound interest as a savings multiplier",
                "Emergency fund as distinct from investment savings",
                "Goal-amount-timeline linkage"
            ],
            variableAspects: [
                "Compound interest calculator complexity",
                "Emergency fund size range shown (3 vs 6 months)",
                "Types of savings goals used as examples"
            ],
            coveringLessonIDs: ["bc_03", "bc_04", "ws_04", "mm_04"],
            primaryWorldIDs: ["budget_city", "wall_street"],
            recommendedAssessments: [.simulation, .productionTask],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "SS-3",
            gradeCode: "12-SS-3",
            topicArea: .spendingAndSaving,
            competencyStatement: "Compare and evaluate financial institutions and their products.",
            performanceIndicators: [
                "Distinguish between commercial banks, credit unions, and online banks.",
                "Compare checking and savings account features (interest rates, fees, minimums).",
                "Explain the role of the FDIC and NCUA in protecting deposits.",
                "Identify the benefits of high-yield savings accounts vs. traditional savings accounts."
            ],
            knowledgeAndSkills: [
                "Compare APY across different savings account types",
                "Identify FDIC/NCUA insurance limits and what they cover",
                "Explain credit union membership advantages",
                "Evaluate bank fees and their impact on effective savings"
            ],
            invariantConcepts: [
                "FDIC insurance (up to $250k per depositor per institution)",
                "Checking vs. savings account purposes",
                "APY as the correct measure of savings account return",
                "Credit unions as nonprofit alternatives to banks"
            ],
            variableAspects: [
                "Specific institutions named as examples",
                "Whether online-only banks are emphasized",
                "Depth of fee analysis"
            ],
            coveringLessonIDs: ["bc_05", "bc_09"],
            primaryWorldIDs: ["budget_city"],
            recommendedAssessments: [.knowledgeQuiz, .scenarioBased],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "SS-4",
            gradeCode: "12-SS-4",
            topicArea: .spendingAndSaving,
            competencyStatement: "Analyze the impact of consumer purchasing decisions, including the role of advertising and marketing.",
            performanceIndicators: [
                "Describe psychological and social factors that influence spending behavior.",
                "Evaluate the long-term cost of impulse purchases and lifestyle inflation.",
                "Identify common marketing tactics used to encourage spending.",
                "Apply strategies to make deliberate spending decisions aligned with goals."
            ],
            knowledgeAndSkills: [
                "Identify at least five psychological spending triggers",
                "Calculate the long-term cost of recurring discretionary purchases",
                "Recognize dark-pattern advertising in digital environments",
                "Use a waiting-period strategy for non-essential purchases"
            ],
            invariantConcepts: [
                "Advertising's role in shaping perceived needs",
                "Impulse buying cost calculation",
                "Social comparison and spending",
                "Deliberate vs. reactive spending"
            ],
            variableAspects: [
                "Marketing examples used (tune to social media platforms teen uses)",
                "Depth of psychological model introduced",
                "Tone: cautionary vs. empowering"
            ],
            coveringLessonIDs: ["bc_10", "mm_02", "mm_03", "bc_02"],
            primaryWorldIDs: ["budget_city", "money_mindset"],
            recommendedAssessments: [.reflection, .scenarioBased],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "SS-5",
            gradeCode: "12-SS-5",
            topicArea: .spendingAndSaving,
            competencyStatement: "Evaluate the opportunity cost of financial decisions.",
            performanceIndicators: [
                "Apply the concept of opportunity cost to personal spending and saving decisions.",
                "Explain the trade-off between current consumption and future financial security.",
                "Use cost-benefit analysis to evaluate major purchasing decisions.",
                "Describe how small daily spending decisions compound over time."
            ],
            knowledgeAndSkills: [
                "Define opportunity cost precisely",
                "Apply opportunity cost to at least three personal financial decisions",
                "Calculate the investment value of a foregone purchase over 10 and 30 years",
                "Distinguish sunk cost from opportunity cost"
            ],
            invariantConcepts: [
                "Opportunity cost definition and application",
                "Sunk cost fallacy distinction",
                "Compound effect of small spending decisions",
                "Every financial choice has an alternative foregone"
            ],
            variableAspects: [
                "Dollar amounts and time horizons in examples",
                "Categories of purchases analyzed",
                "Whether formal cost-benefit framework is introduced"
            ],
            coveringLessonIDs: ["bc_06", "mm_03", "ab_06"],
            primaryWorldIDs: ["budget_city", "money_mindset"],
            recommendedAssessments: [.knowledgeQuiz, .reflection],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "SS-6",
            gradeCode: "12-SS-6",
            topicArea: .spendingAndSaving,
            competencyStatement: "Explain how to be a responsible user of financial services and a savvy consumer.",
            performanceIndicators: [
                "Describe consumer rights and protections under federal law (CFPB, FTC).",
                "Identify common consumer fraud and scam tactics.",
                "Explain how to file a complaint with a regulatory agency.",
                "Evaluate product and service purchases using comparison shopping and reviews."
            ],
            knowledgeAndSkills: [
                "Name key consumer protection agencies and their role",
                "Identify five common scam categories targeting teens",
                "Know how to dispute a fraudulent charge",
                "Apply comparison shopping to a real purchase decision"
            ],
            invariantConcepts: [
                "CFPB and FTC consumer protection roles",
                "Consumer rights to dispute and redress",
                "Fraud and scam recognition",
                "Comparison shopping as a standard practice"
            ],
            variableAspects: [
                "Scam examples chosen (tune to current scams relevant to teen's platforms)",
                "Level of detail on regulatory agencies",
                "Whether FTC complaint process is walked through"
            ],
            coveringLessonIDs: ["bc_07", "cc_07", "mm_07", "bc_11"],
            primaryWorldIDs: ["budget_city", "credit_city", "money_mindset"],
            recommendedAssessments: [.scenarioBased, .knowledgeQuiz],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        // ===================================================================
        // TOPIC 3 — CREDIT AND DEBT (CD)   6 standards
        // ===================================================================

        JSStandard(
            id: "CD-1",
            gradeCode: "12-CD-1",
            topicArea: .creditAndDebt,
            competencyStatement: "Explain how credit works and its role in personal finance.",
            performanceIndicators: [
                "Define credit and explain the relationship between borrower and lender.",
                "Describe the types of credit available (revolving, installment, open).",
                "Explain the concept of the Annual Percentage Rate (APR) and its effect on total cost.",
                "Calculate the total cost of a loan given principal, rate, and term."
            ],
            knowledgeAndSkills: [
                "Define credit, creditor, and debtor",
                "Distinguish revolving from installment credit",
                "Calculate total interest paid on a simple loan",
                "Explain why APR is the correct comparison metric for loan costs"
            ],
            invariantConcepts: [
                "Credit as borrowed money that must be repaid with interest",
                "APR as the total annualized cost of borrowing",
                "Revolving vs. installment credit distinction",
                "Total cost of credit > face value of loan"
            ],
            variableAspects: [
                "Loan scenarios used in calculations",
                "Complexity of APR calculation shown",
                "Credit types illustrated (adapt to user's goals)"
            ],
            coveringLessonIDs: ["cc_01", "cc_04", "cc_05", "ab_06"],
            primaryWorldIDs: ["credit_city"],
            recommendedAssessments: [.knowledgeQuiz, .simulation],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "CD-2",
            gradeCode: "12-CD-2",
            topicArea: .creditAndDebt,
            competencyStatement: "Describe the components of a credit report and credit score and how they affect financial opportunities.",
            performanceIndicators: [
                "Identify the information contained in a credit report (payment history, balances, inquiries, public records).",
                "Explain the five FICO score factors and their approximate weights.",
                "Describe how to obtain and review a free credit report.",
                "Identify actions that positively and negatively affect a credit score."
            ],
            knowledgeAndSkills: [
                "Name the three major credit bureaus",
                "List and weight the five FICO factors",
                "Access AnnualCreditReport.com",
                "Identify at least five behaviors that improve or damage credit score"
            ],
            invariantConcepts: [
                "Five FICO factors: payment history (35%), amounts owed (30%), length (15%), new credit (10%), mix (10%)",
                "Three bureaus: Equifax, Experian, TransUnion",
                "Free annual credit report right (AnnualCreditReport.com)",
                "Credit reports and scores are distinct documents/numbers"
            ],
            variableAspects: [
                "Depth of each FICO factor explanation",
                "Score range visualization style",
                "Which bureau is shown as the example"
            ],
            coveringLessonIDs: ["cc_02", "cc_03", "cc_07"],
            primaryWorldIDs: ["credit_city"],
            recommendedAssessments: [.knowledgeQuiz, .productionTask],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "CD-3",
            gradeCode: "12-CD-3",
            topicArea: .creditAndDebt,
            competencyStatement: "Explain responsible credit use and strategies to build and maintain good credit.",
            performanceIndicators: [
                "Describe strategies for building credit as a young person with limited credit history.",
                "Explain how to use credit cards responsibly to avoid debt.",
                "Identify the risks of co-signing a loan.",
                "Develop a personal plan to establish a credit history."
            ],
            knowledgeAndSkills: [
                "Identify credit-building strategies available to teens (secured cards, authorized user status)",
                "Explain the pay-in-full-every-month rule",
                "Describe co-signer liability",
                "Create a 12-month credit-building action plan"
            ],
            invariantConcepts: [
                "Pay-in-full eliminates interest charges",
                "Authorized user strategy for teens",
                "Secured credit card as a first card option",
                "Co-signing creates full liability for the co-signer"
            ],
            variableAspects: [
                "Specific card products named",
                "Timeline of credit-building steps",
                "Whether credit-builder loans are introduced"
            ],
            coveringLessonIDs: ["cc_03", "cc_05", "ab_03", "cc_10"],
            primaryWorldIDs: ["credit_city", "adulting_basics"],
            recommendedAssessments: [.productionTask, .scenarioBased],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "CD-4",
            gradeCode: "12-CD-4",
            topicArea: .creditAndDebt,
            competencyStatement: "Evaluate the consequences of poor credit management and the impact of debt.",
            performanceIndicators: [
                "Calculate the true cost of carrying a credit card balance (minimum payment trap).",
                "Describe the consequences of defaulting on a debt.",
                "Explain how debt affects financial choices and life outcomes.",
                "Identify debt management and repayment strategies."
            ],
            knowledgeAndSkills: [
                "Calculate total repayment cost using minimum payments",
                "Describe credit score impact of late payments and default",
                "Explain debt avalanche vs. debt snowball repayment methods",
                "Identify when debt is unsustainable"
            ],
            invariantConcepts: [
                "Minimum payment trap mathematics",
                "Default consequences (score damage, collections, judgments)",
                "Debt avalanche and snowball as repayment frameworks",
                "Seven-year negative item lifespan on credit report"
            ],
            variableAspects: [
                "Debt amounts and rates used in scenarios",
                "Which repayment method is shown first",
                "Depth of legal consequences of default"
            ],
            coveringLessonIDs: ["cc_05", "cc_06", "cc_08"],
            primaryWorldIDs: ["credit_city"],
            recommendedAssessments: [.simulation, .scenarioBased],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "CD-5",
            gradeCode: "12-CD-5",
            topicArea: .creditAndDebt,
            competencyStatement: "Describe the role of financial institutions and regulations in the credit market.",
            performanceIndicators: [
                "Explain how lenders assess creditworthiness.",
                "Describe the Truth in Lending Act (TILA) and what disclosures lenders must provide.",
                "Explain the role of the Consumer Financial Protection Bureau (CFPB).",
                "Identify predatory lending practices and how to avoid them."
            ],
            knowledgeAndSkills: [
                "Explain what lenders look for in a loan application",
                "Know Truth in Lending Act disclosure requirements",
                "Identify predatory loan features (balloon payments, pre-payment penalties)",
                "Explain CFPB complaint process"
            ],
            invariantConcepts: [
                "Truth in Lending Act: APR disclosure requirement",
                "CFPB as primary consumer protection regulator for credit",
                "Predatory lending red flags",
                "Lender creditworthiness criteria (the 5 Cs of credit)"
            ],
            variableAspects: [
                "Depth of TILA explanation",
                "Predatory product examples emphasized",
                "Whether the 5 Cs are introduced formally or informally"
            ],
            coveringLessonIDs: ["cc_06", "cc_09", "mm_07"],
            primaryWorldIDs: ["credit_city"],
            recommendedAssessments: [.knowledgeQuiz, .scenarioBased],
            requiresNewLesson: true,
            gapDescription: "cc_09 (How Lenders Actually Decide) now covers creditworthiness assessment and the 5 Cs, and mm_07 covers the CFPB's regulatory role. Remaining gap: Truth in Lending Act (TILA) disclosure requirements are not taught in any shipped lesson."
        ),

        JSStandard(
            id: "CD-6",
            gradeCode: "12-CD-6",
            topicArea: .creditAndDebt,
            competencyStatement: "Explain the costs and benefits of student loans and other post-secondary financing.",
            performanceIndicators: [
                "Compare federal and private student loans (rates, protections, repayment options).",
                "Explain FAFSA and the process for determining financial aid eligibility.",
                "Calculate the debt-to-expected-income ratio for a proposed degree.",
                "Identify loan forgiveness and income-driven repayment programs."
            ],
            knowledgeAndSkills: [
                "Distinguish subsidized from unsubsidized federal loans",
                "Explain FAFSA and Expected Family Contribution",
                "Calculate whether a degree's expected salary supports its debt load",
                "Name income-driven repayment plan options"
            ],
            invariantConcepts: [
                "Federal vs. private loan protections",
                "FAFSA as required for federal aid",
                "Debt-to-income ratio as a key decision metric for education loans",
                "Income-Driven Repayment (IDR) exists as a safety net"
            ],
            variableAspects: [
                "Specific loan programs detailed",
                "Depth of IDR plan explanation",
                "Whether PLUS loans are covered"
            ],
            coveringLessonIDs: ["ab_04", "ab_05"],
            primaryWorldIDs: ["adulting_basics"],
            recommendedAssessments: [.scenarioBased, .productionTask],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        // ===================================================================
        // TOPIC 4 — INVESTING (IV)   6 standards
        // ===================================================================

        JSStandard(
            id: "IV-1",
            gradeCode: "12-IV-1",
            topicArea: .investing,
            competencyStatement: "Explain the benefits and risks of investing and the role of investing in building wealth.",
            performanceIndicators: [
                "Explain the relationship between risk and return.",
                "Describe the role of investing in long-term financial planning.",
                "Contrast saving (low risk, low return) with investing (higher risk, higher return).",
                "Explain how inflation erodes the purchasing power of saved money."
            ],
            knowledgeAndSkills: [
                "Explain risk-return trade-off",
                "Calculate inflation's effect on purchasing power",
                "Contrast savings account vs. investment account expected returns",
                "Connect investing to retirement and long-term goals"
            ],
            invariantConcepts: [
                "Risk-return relationship",
                "Inflation as the enemy of uninvested cash",
                "Investing as essential for long-term wealth building",
                "Time in market vs. timing the market"
            ],
            variableAspects: [
                "Investment examples chosen",
                "Complexity of inflation math shown",
                "Time horizon of return projections"
            ],
            coveringLessonIDs: ["ws_01", "ws_09", "ws_04"],
            primaryWorldIDs: ["wall_street"],
            recommendedAssessments: [.knowledgeQuiz, .reflection],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "IV-2",
            gradeCode: "12-IV-2",
            topicArea: .investing,
            competencyStatement: "Describe various investment vehicles and their characteristics.",
            performanceIndicators: [
                "Describe characteristics of stocks, bonds, mutual funds, ETFs, and real estate.",
                "Explain how each investment vehicle generates returns (dividends, interest, capital gains, rent).",
                "Compare liquidity, risk, and return for each vehicle type.",
                "Identify age-appropriate investment vehicles."
            ],
            knowledgeAndSkills: [
                "Define stocks, bonds, mutual funds, ETFs, REITs",
                "Explain how each generates income for the investor",
                "Compare liquidity of each vehicle",
                "Identify which vehicles are most appropriate for teens"
            ],
            invariantConcepts: [
                "The four return mechanisms: dividends, interest, capital gains, rent",
                "Bonds as lower-risk, lower-return than stocks",
                "Liquidity spectrum from cash to real estate",
                "REITs as a way to access real estate without direct ownership"
            ],
            variableAspects: [
                "Which vehicle is introduced first",
                "Whether derivatives, commodities, or alternatives are mentioned",
                "Depth of bond type breakdown (Treasury, corporate, municipal)"
            ],
            coveringLessonIDs: ["ws_01", "ws_03", "ws_07", "ws_11", "re_06"],
            primaryWorldIDs: ["wall_street", "real_estate"],
            recommendedAssessments: [.knowledgeQuiz, .scenarioBased],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "IV-3",
            gradeCode: "12-IV-3",
            topicArea: .investing,
            competencyStatement: "Explain the concept of diversification and how it manages investment risk.",
            performanceIndicators: [
                "Define diversification and explain how it reduces unsystematic risk.",
                "Describe asset allocation across stocks, bonds, and cash.",
                "Explain how index funds and ETFs provide instant diversification.",
                "Calculate a basic asset allocation based on investment goals and time horizon."
            ],
            knowledgeAndSkills: [
                "Explain why holding many assets reduces overall portfolio risk",
                "Distinguish systematic (market) from unsystematic (company-specific) risk",
                "Calculate an age-appropriate stock/bond allocation",
                "Explain why a single-stock portfolio is riskier than an index fund"
            ],
            invariantConcepts: [
                "Diversification reduces company-specific risk",
                "Asset allocation as the primary driver of portfolio risk",
                "Index funds as diversification tools",
                "Age-appropriate allocation adjustments"
            ],
            variableAspects: [
                "Asset allocation rule shown (110-age rule vs. other heuristics)",
                "Number of asset classes introduced",
                "Depth of Modern Portfolio Theory explanation"
            ],
            coveringLessonIDs: ["ws_03", "ws_09", "ws_07"],
            primaryWorldIDs: ["wall_street"],
            recommendedAssessments: [.simulation, .productionTask],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "IV-4",
            gradeCode: "12-IV-4",
            topicArea: .investing,
            competencyStatement: "Explain the power of compound interest and time in building wealth.",
            performanceIndicators: [
                "Calculate compound growth using the compound interest formula.",
                "Apply the Rule of 72 to estimate investment doubling time.",
                "Demonstrate the dramatic difference in outcomes when investing starts early vs. late.",
                "Explain why time in the market matters more than timing the market."
            ],
            knowledgeAndSkills: [
                "Apply A = P(1 + r/n)^(nt) to real scenarios",
                "Use Rule of 72 to estimate doubling time",
                "Calculate the 'cost' of waiting 10 years to start investing",
                "Explain compounding verbally and with numbers"
            ],
            invariantConcepts: [
                "Compound interest formula",
                "Rule of 72",
                "Starting early as more powerful than investing more later",
                "Reinvested returns generating their own returns"
            ],
            variableAspects: [
                "Return rate assumption used (7% vs. 10%)",
                "Time horizons shown",
                "Whether geometric vs. arithmetic mean is mentioned"
            ],
            coveringLessonIDs: ["ws_04", "ws_08"],
            primaryWorldIDs: ["wall_street"],
            recommendedAssessments: [.simulation, .knowledgeQuiz],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "IV-5",
            gradeCode: "12-IV-5",
            topicArea: .investing,
            competencyStatement: "Describe tax-advantaged savings and investment accounts.",
            performanceIndicators: [
                "Explain the difference between traditional and Roth accounts.",
                "Describe the purpose and contribution limits of IRAs and 401(k)s.",
                "Explain the benefit of employer matching in a 401(k).",
                "Identify which account types are most advantageous for young investors."
            ],
            knowledgeAndSkills: [
                "Distinguish pre-tax (Traditional) from post-tax (Roth) accounts",
                "Know current IRA and 401k contribution limits",
                "Calculate the value of a 401k employer match",
                "Explain why a Roth IRA is typically optimal for teens"
            ],
            invariantConcepts: [
                "Tax-deferred vs. tax-free growth distinction",
                "Employer match as 50-100% instant return",
                "IRA requires earned income",
                "Roth IRA preferred for low current tax bracket investors"
            ],
            variableAspects: [
                "Whether HSA is introduced as 'triple tax advantage'",
                "Depth of Required Minimum Distribution explanation",
                "529 college savings account inclusion"
            ],
            coveringLessonIDs: ["ws_05", "ws_06"],
            primaryWorldIDs: ["wall_street"],
            recommendedAssessments: [.knowledgeQuiz, .scenarioBased],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "IV-6",
            gradeCode: "12-IV-6",
            topicArea: .investing,
            competencyStatement: "Evaluate investment strategies in the context of personal financial goals.",
            performanceIndicators: [
                "Match investment strategy to time horizon and risk tolerance.",
                "Evaluate dollar-cost averaging as a strategy for regular investors.",
                "Compare passive (index) vs. active investing and their long-term outcomes.",
                "Develop a simple investment plan aligned with personal goals."
            ],
            knowledgeAndSkills: [
                "Select investment vehicles appropriate for each time horizon",
                "Explain why passive index investing outperforms active management over time",
                "Create a written investment plan with goals, timeline, and vehicle choices",
                "Apply DCA to a regular income scenario"
            ],
            invariantConcepts: [
                "Time horizon determines appropriate risk level",
                "Passive investing typically outperforms active over 20+ years",
                "DCA reduces timing risk",
                "Written investment plan as a decision framework"
            ],
            variableAspects: [
                "Complexity of investment plan template",
                "Whether alternative strategies (factor investing, ESG) are mentioned",
                "Specific platform or brokerage examples"
            ],
            coveringLessonIDs: ["ws_08", "ws_09", "ws_10"],
            primaryWorldIDs: ["wall_street"],
            recommendedAssessments: [.productionTask, .scenarioBased],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        // ===================================================================
        // TOPIC 5 — MANAGING RISK (MR)   5 standards
        // ===================================================================

        JSStandard(
            id: "MR-1",
            gradeCode: "12-MR-1",
            topicArea: .managingRisk,
            competencyStatement: "Explain the concept of risk and strategies for managing personal financial risk.",
            performanceIndicators: [
                "Define risk and identify personal financial risks (income loss, property loss, liability, health).",
                "Describe four risk management strategies: avoidance, reduction, retention, transfer.",
                "Explain how each strategy applies to a real financial scenario.",
                "Calculate the cost of retaining risk vs. transferring it (self-insurance vs. purchasing insurance)."
            ],
            knowledgeAndSkills: [
                "Categorize financial risks by type",
                "Apply the four risk management strategies to real scenarios",
                "Explain why risk retention (self-insuring) is sometimes rational",
                "Calculate break-even point for insurance purchase"
            ],
            invariantConcepts: [
                "Four risk management strategies: avoidance, reduction, retention, transfer",
                "Insurance as risk transfer",
                "Emergency fund as risk retention strategy",
                "Not all risks can be eliminated"
            ],
            variableAspects: [
                "Risk scenarios used as examples",
                "Depth of cost-benefit analysis for insurance",
                "Whether catastrophic vs. minor risk distinction is formalized"
            ],
            coveringLessonIDs: ["ir_01", "bc_04"],
            primaryWorldIDs: ["insurance_risk", "budget_city"],
            recommendedAssessments: [.knowledgeQuiz, .scenarioBased],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "MR-2",
            gradeCode: "12-MR-2",
            topicArea: .managingRisk,
            competencyStatement: "Explain the purpose and importance of health insurance.",
            performanceIndicators: [
                "Describe the components of a health insurance plan (premium, deductible, copay, coinsurance, out-of-pocket max).",
                "Compare plan types (HMO, PPO, HDHP) and identify which is appropriate for different situations.",
                "Explain how HSAs work with HDHPs and their tax advantages.",
                "Identify options for obtaining health insurance (employer, marketplace, Medicaid, parents' plan until 26)."
            ],
            knowledgeAndSkills: [
                "Define premium, deductible, copay, coinsurance, out-of-pocket max",
                "Compare HMO vs. PPO for a given healthcare use scenario",
                "Explain HSA triple tax advantage",
                "Know you can stay on parents' plan until age 26"
            ],
            invariantConcepts: [
                "Premium vs. deductible trade-off",
                "Out-of-pocket maximum as the true catastrophic cost cap",
                "HSA requires HDHP enrollment",
                "Stay-on-parents-plan-until-26 ACA provision"
            ],
            variableAspects: [
                "Specific plan cost examples shown",
                "Whether Medicaid eligibility is detailed",
                "Depth of HSA investment explanation"
            ],
            coveringLessonIDs: ["ir_02"],
            primaryWorldIDs: ["insurance_risk"],
            recommendedAssessments: [.knowledgeQuiz, .scenarioBased],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "MR-3",
            gradeCode: "12-MR-3",
            topicArea: .managingRisk,
            competencyStatement: "Explain the role and features of property and liability insurance.",
            performanceIndicators: [
                "Describe the coverage provided by auto insurance (liability, collision, comprehensive).",
                "Explain renters insurance and what it covers.",
                "Calculate the effect of deductible choices on premium cost.",
                "Identify factors that affect auto insurance premiums (age, driving record, vehicle type, location)."
            ],
            knowledgeAndSkills: [
                "Distinguish liability from collision from comprehensive auto coverage",
                "Explain why renters insurance is worth the cost",
                "Calculate premium-deductible trade-off",
                "Identify controllable factors that reduce auto insurance premiums"
            ],
            invariantConcepts: [
                "Liability coverage protects others, not your own vehicle",
                "State minimum liability requirements exist",
                "Renters insurance covers personal property, not the building",
                "Higher deductible = lower premium = higher self-retention"
            ],
            variableAspects: [
                "State minimum coverage requirements shown (personalized by user state)",
                "Whether umbrella policies are mentioned",
                "Depth of claims process explanation"
            ],
            coveringLessonIDs: ["ir_03", "ir_04", "re_05", "ab_06"],
            primaryWorldIDs: ["insurance_risk"],
            recommendedAssessments: [.knowledgeQuiz, .scenarioBased],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "MR-4",
            gradeCode: "12-MR-4",
            topicArea: .managingRisk,
            competencyStatement: "Explain the purpose of life insurance and when it is appropriate.",
            performanceIndicators: [
                "Describe the purpose of life insurance and who needs it.",
                "Differentiate between term and permanent (whole/universal) life insurance.",
                "Explain why young single adults often do not need life insurance.",
                "Identify when life insurance becomes appropriate in a financial plan."
            ],
            knowledgeAndSkills: [
                "Explain life insurance purpose: income replacement for dependents",
                "Distinguish term from whole life insurance",
                "Know that employer-provided life insurance is often insufficient",
                "Apply the 'do you have dependents?' decision framework"
            ],
            invariantConcepts: [
                "Life insurance purpose: replace income for financial dependents",
                "Term life: pure protection, lower cost",
                "Whole/universal life: investment component, higher cost",
                "Most teens/young adults without dependents do not need life insurance"
            ],
            variableAspects: [
                "Depth of permanent life insurance critique",
                "Whether disability insurance is introduced alongside",
                "Cost comparison examples used"
            ],
            coveringLessonIDs: ["ir_05"],
            primaryWorldIDs: ["insurance_risk"],
            recommendedAssessments: [.knowledgeQuiz, .reflection],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "MR-5",
            gradeCode: "12-MR-5",
            topicArea: .managingRisk,
            competencyStatement: "Explain the role of government programs in providing financial security.",
            performanceIndicators: [
                "Describe the purpose and funding of Social Security and Medicare.",
                "Explain unemployment insurance and how it works.",
                "Describe Medicaid and CHIP and who qualifies.",
                "Explain why government programs supplement but do not replace personal financial planning."
            ],
            knowledgeAndSkills: [
                "Explain Social Security as a government pension funded by FICA",
                "Describe unemployment insurance eligibility and benefit calculation",
                "Know Medicaid vs. Medicare distinction",
                "Explain why Social Security alone is insufficient for retirement"
            ],
            invariantConcepts: [
                "Social Security funded by current workers' FICA taxes (pay-as-you-go)",
                "Unemployment insurance as temporary income replacement",
                "Medicaid (means-tested) vs. Medicare (age-based) distinction",
                "Government programs are floors, not ceilings, for financial security"
            ],
            variableAspects: [
                "Depth of Social Security benefit calculation",
                "Whether disability insurance (SSDI) is covered",
                "State-level unemployment benefit differences"
            ],
            coveringLessonIDs: ["ir_06", "tt_04"],
            primaryWorldIDs: ["insurance_risk", "tax_town"],
            recommendedAssessments: [.knowledgeQuiz, .reflection],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        // ===================================================================
        // TOPIC 6 — FINANCIAL DECISION MAKING (FDM)   4 standards
        // ===================================================================

        JSStandard(
            id: "FDM-1",
            gradeCode: "12-FDM-1",
            topicArea: .financialDecisionMaking,
            competencyStatement: "Apply a rational decision-making process to financial decisions.",
            performanceIndicators: [
                "Apply a structured decision-making framework (identify problem, gather information, evaluate alternatives, choose, act, reflect) to financial scenarios.",
                "Explain the role of values and goals in financial decision-making.",
                "Identify factors that complicate financial decisions (emotions, biases, social pressure).",
                "Evaluate a past financial decision and identify what you would do differently."
            ],
            knowledgeAndSkills: [
                "Apply a six-step financial decision framework",
                "Identify personal values that drive financial choices",
                "Name at least five cognitive biases affecting financial decisions",
                "Conduct a post-decision review on a real purchase"
            ],
            invariantConcepts: [
                "Structured decision-making process",
                "Values as inputs to financial decisions",
                "Cognitive biases distort rational choice",
                "Post-decision reflection as a learning tool"
            ],
            variableAspects: [
                "Which decision framework is used (vary the number of steps)",
                "Which biases are introduced (tune to user's demonstrated behaviors)",
                "Complexity of scenarios used for practice"
            ],
            coveringLessonIDs: ["mm_01", "mm_04", "mm_06", "mm_11"],
            primaryWorldIDs: ["money_mindset"],
            recommendedAssessments: [.reflection, .scenarioBased],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "FDM-2",
            gradeCode: "12-FDM-2",
            topicArea: .financialDecisionMaking,
            competencyStatement: "Explain how economic conditions affect personal financial decisions.",
            performanceIndicators: [
                "Describe how inflation, interest rates, and unemployment affect personal finances.",
                "Explain how recessions affect income, employment, and investment values.",
                "Identify how monetary policy (Federal Reserve) affects borrowing costs.",
                "Adjust personal financial strategies in response to changing economic conditions."
            ],
            knowledgeAndSkills: [
                "Explain how rising inflation erodes purchasing power",
                "Describe how Fed rate increases affect mortgage and credit card rates",
                "Identify strategies to protect finances during a recession",
                "Connect macroeconomic events to personal financial outcomes"
            ],
            invariantConcepts: [
                "Inflation reduces purchasing power of savings",
                "Federal Reserve sets benchmark interest rates affecting all borrowing",
                "Recessions increase unemployment risk",
                "Diversification and emergency funds hedge economic risk"
            ],
            variableAspects: [
                "Specific recent economic events referenced",
                "Depth of monetary policy mechanism explanation",
                "Whether GDP and economic indicators are defined"
            ],
            coveringLessonIDs: ["mm_08", "bc_01", "ws_09"],
            primaryWorldIDs: ["money_mindset", "wall_street"],
            recommendedAssessments: [.knowledgeQuiz, .reflection],
            requiresNewLesson: false,
            gapDescription: nil
        ),

        JSStandard(
            id: "FDM-3",
            gradeCode: "12-FDM-3",
            topicArea: .financialDecisionMaking,
            competencyStatement: "Explain the role of financial planning in achieving life goals.",
            performanceIndicators: [
                "Develop a comprehensive personal financial plan with short-, medium-, and long-term goals.",
                "Identify the components of a financial plan (income, spending, saving, investing, insurance, estate).",
                "Explain when and how to use professional financial services.",
                "Describe the credentials and roles of financial professionals (CFP, CPA, insurance agent)."
            ],
            knowledgeAndSkills: [
                "Create a written financial plan with goals and action steps",
                "Name all components of a complete financial plan",
                "Explain when a CFP vs. CPA is the right professional",
                "Understand the fiduciary standard"
            ],
            invariantConcepts: [
                "Financial plan as a living document that changes with life stages",
                "Six components of a complete plan: income, spending, saving, investing, risk management, estate",
                "Fiduciary standard vs. suitability standard for advisors",
                "CFP as the credential for comprehensive financial planning"
            ],
            variableAspects: [
                "Goal timeline examples used",
                "Depth of estate planning introduction",
                "Whether robo-advisors vs. human advisors are compared"
            ],
            coveringLessonIDs: ["mm_09", "mm_04", "mm_06"],
            primaryWorldIDs: ["money_mindset"],
            recommendedAssessments: [.productionTask, .reflection],
            requiresNewLesson: false,
            gapDescription: nil
            ),

        JSStandard(
            id: "FDM-4",
            gradeCode: "12-FDM-4",
            topicArea: .financialDecisionMaking,
            competencyStatement: "Explain how to find, evaluate, and use financial information.",
            performanceIndicators: [
                "Identify credible sources of financial information (IRS.gov, CFPB, SEC, consumer.gov).",
                "Evaluate financial advice for conflicts of interest and reliability.",
                "Describe how to use basic financial calculators and tools.",
                "Explain the difference between financial advice and financial education."
            ],
            knowledgeAndSkills: [
                "List five credible government and nonprofit financial resources",
                "Apply a credibility checklist to financial information sources",
                "Use compound interest, loan payoff, and budget calculators",
                "Distinguish licensed financial advice from educational content"
            ],
            invariantConcepts: [
                "Government sources (IRS, CFPB, SEC, SSA) as authoritative",
                "Conflicts of interest in financial media",
                "Financial education vs. regulated financial advice distinction",
                "Tool literacy: basic financial calculators"
            ],
            variableAspects: [
                "Specific websites featured in lesson",
                "Depth of conflict-of-interest analysis",
                "Whether social media financial influencer critique is included"
            ],
            coveringLessonIDs: ["mm_10", "bc_07", "bc_10", "mm_01"],
            primaryWorldIDs: ["money_mindset", "budget_city"],
            recommendedAssessments: [.reflection, .productionTask],
            requiresNewLesson: false,
            gapDescription: nil
        )
    ]

    // -----------------------------------------------------------------------
    // MARK: - Lookup Helpers
    // -----------------------------------------------------------------------

    /// All standards for a given topic area
    static func standards(for topic: JSTopicArea) -> [JSStandard] {
        allStandards.filter { $0.topicArea == topic }
    }

    /// Standards a given lesson covers (partial coverage still counts)
    static func standards(coveredByLesson lessonID: String) -> [JSStandard] {
        allStandards.filter { $0.coveringLessonIDs.contains(lessonID) }
    }

    /// Standards covered (at least partially) by a given world
    static func standards(coveredByWorld worldID: String) -> [JSStandard] {
        allStandards.filter { $0.primaryWorldIDs.contains(worldID) }
    }

    /// Standards the student currently has NO lesson coverage for
    static func uncoveredStandards(completedLessons: [String]) -> [JSStandard] {
        allStandards.filter { standard in
            standard.coveringLessonIDs.isEmpty ||
            !standard.coveringLessonIDs.contains(where: { completedLessons.contains($0) })
        }
    }

    /// Standards "live" in a student's life based on their situation and goals
    static func liveStandards(for user: EcilyUser) -> [JSStandard] {
        var live: [JSStandard] = []

        // Earning income standards are live for anyone with a job or side hustle
        if [MoneySituation.partTimeJob, .fullTimeJob, .allowanceGifts].contains(user.moneySituation) {
            live.append(contentsOf: standards(for: .earningIncome))
        }

        // Spending/saving is always live
        live.append(contentsOf: standards(for: .spendingAndSaving))

        // Credit is live for 16+ (approaching independent financial life)
        if user.age >= 16 {
            live.append(contentsOf: standards(for: .creditAndDebt))
        }

        // Investing is live for anyone with savings goals or existing portfolio
        if user.goals.contains(.startInvesting) || user.portfolio.totalValue > 0 {
            live.append(contentsOf: standards(for: .investing))
        }

        // Risk management becomes live at 17+ (approaching insurance independence).
        // NOTE: This gate only shapes AI-coach guidance (GroqService feeds the
        // result into the coach prompt). It does NOT block lesson credit,
        // mastery, or coverage tracking — JSStandardTracker and
        // coverageMatrix(completedLessons:) count completed ir_*/risk lessons
        // for all ages, matching the worlds being visible to all ages.
        if user.age >= 17 {
            live.append(contentsOf: standards(for: .managingRisk))
        }

        // Financial decision making is always live
        live.append(contentsOf: standards(for: .financialDecisionMaking))

        return live.removingDuplicates()
    }

    // -----------------------------------------------------------------------
    // MARK: - Compliance Report Generation
    // -----------------------------------------------------------------------

    static func complianceReport(
        for user: EcilyUser,
        studentProgress: [JSStudentProgress]
    ) -> JSComplianceReport {

        let progressByTopic = Dictionary(grouping: studentProgress) { progress -> JSTopicArea in
            allStandards.first(where: { $0.id == progress.standardID })?.topicArea ?? .financialDecisionMaking
        }

        let satisfied = studentProgress.filter { $0.isSatisfied }.count

        return JSComplianceReport(
            generatedAt: Date(),
            studentName: user.name,
            totalStandards: allStandards.count,
            satisfiedStandards: satisfied,
            progressByTopic: progressByTopic
        )
    }

    // -----------------------------------------------------------------------
    // MARK: - Coverage Matrix (for teacher/parent dashboard)
    // -----------------------------------------------------------------------

    /// Returns a flat mapping of standardID -> [lessonID] that have been completed
    static func coverageMatrix(completedLessons: [String]) -> [String: [String]] {
        var matrix: [String: [String]] = [:]
        for standard in allStandards {
            let covered = standard.coveringLessonIDs.filter { completedLessons.contains($0) }
            matrix[standard.id] = covered
        }
        return matrix
    }

    // -----------------------------------------------------------------------
    // MARK: - Gap Analysis (static, for curriculum planning)
    // -----------------------------------------------------------------------

    static var standardGaps: [JSStandard] {
        allStandards.filter { $0.requiresNewLesson }
    }

    static var criticalGaps: [JSStandard] {
        standardGaps.filter {
            $0.coveringLessonIDs.isEmpty
        }
    }
}

// ---------------------------------------------------------------------------
// MARK: - World-to-Standard Mapping (the 10 Worlds)
// ---------------------------------------------------------------------------

/// Maps each Ecily world ID to the Jump$tart standards it is designed to
/// satisfy, and the standard IDs that still have gaps within that world.
struct JSWorldMapping {
    let worldID: String
    let worldName: String
    let primaryStandardIDs: [String]
    let partialStandardIDs: [String]
    let gapStandardIDs: [String]
    let notes: String
}

enum JSWorldMappings {
    static let all: [JSWorldMapping] = [

        JSWorldMapping(
            worldID: "wall_street",
            worldName: "Wall Street",
            primaryStandardIDs: ["IV-1", "IV-2", "IV-3", "IV-4", "IV-5", "IV-6"],
            partialStandardIDs: ["SS-2", "FDM-2"],
            gapStandardIDs: [],
            notes: "Full coverage of investing standards. Bonds ship as ws_11, closing the former IV-2 gap. The paper trading challenge (ws_10) satisfies the IV-6 production task requirement."
        ),

        JSWorldMapping(
            worldID: "budget_city",
            worldName: "Budget City",
            primaryStandardIDs: ["SS-1", "SS-2", "SS-3", "SS-4", "SS-5"],
            partialStandardIDs: ["MR-1", "FDM-2", "FDM-4"],
            gapStandardIDs: [],
            notes: "All spending/saving standards covered: bc_09 (Choose Your Bank) closes SS-3, bc_10 (How Ads Hack Your Brain) closes SS-4, and bc_11 (P2P payment scams) closes the last SS-6 gap alongside bc_07/cc_07/mm_07."
        ),

        JSWorldMapping(
            worldID: "tax_town",
            worldName: "Tax Town",
            primaryStandardIDs: ["EI-2"],
            partialStandardIDs: ["EI-4", "MR-5"],
            gapStandardIDs: [],
            notes: "Strong on pay stub literacy and filing. EI-4 (self-employment tax) is now fully covered alongside fj_05/fj_07 in First Job, and MR-5 (government safety nets) is covered by ir_06 in Insurance & Risk with tt_04 as support."
        ),

        JSWorldMapping(
            worldID: "credit_city",
            worldName: "Credit City",
            primaryStandardIDs: ["CD-1", "CD-2", "CD-3", "CD-4", "CD-5"],
            partialStandardIDs: ["CD-6", "SS-6"],
            gapStandardIDs: ["CD-5"],
            notes: "Credit fundamentals fully covered: cc_08 (Getting Out of Debt) closes CD-4, cc_09 (How Lenders Actually Decide) covers the 5 Cs for CD-5, and cc_10 (Co-Signing) closes the CD-3 co-signer liability gap — full liability, authorized-user distinction, and DTI impact are now taught directly. Remaining honest gap: TILA disclosures (CD-5) are not taught in any lesson. CD-6 (student loans) is primary in Adulting 101 (ab_04)."
        ),

        JSWorldMapping(
            worldID: "first_job",
            worldName: "First Job",
            primaryStandardIDs: ["EI-1", "EI-4", "EI-5"],
            partialStandardIDs: ["EI-2", "EI-3"],
            gapStandardIDs: [],
            notes: "Resume, interview, negotiation, and side hustle content is strong. fj_07 (Gig Economy Taxes) closes the former EI-4 gap; ab_05 (College vs Trade School) in Adulting 101 closes EI-3."
        ),

        JSWorldMapping(
            worldID: "crypto_zone",
            worldName: "Crypto Zone",
            primaryStandardIDs: [],
            partialStandardIDs: ["IV-1", "MR-1", "IV-6"],
            gapStandardIDs: [],
            notes: "Crypto Zone primarily supports MR-1 (risk management) and IV-1 (risk-return relationship) through its volatility and NFT bubble content. It does not serve as the primary world for any standard but provides valuable reinforcement of risk concepts."
        ),

        JSWorldMapping(
            worldID: "real_estate",
            worldName: "Real Estate",
            primaryStandardIDs: [],
            partialStandardIDs: ["IV-2", "MR-3", "SS-1"],
            gapStandardIDs: [],
            notes: "Covers renting vs buying, mortgages, down payments, equity, and REITs. Supports IV-2 (re_06 — REITs as an investment vehicle), MR-3 (re_05 — renters insurance as a budget line), and SS-1 (re_05 — first apartment budgeting). Insurance standards live in the dedicated Insurance & Risk world."
        ),

        JSWorldMapping(
            worldID: "insurance_risk",
            worldName: "Insurance & Risk",
            primaryStandardIDs: ["MR-1", "MR-2", "MR-3", "MR-4", "MR-5"],
            partialStandardIDs: ["EI-2"],
            gapStandardIDs: [],
            notes: "Dedicated risk world covering all five Managing Risk standards: ir_01 (four risk strategies, MR-1), ir_02 (health insurance, MR-2), ir_03/ir_04 (auto and renters insurance, MR-3), ir_05 (life insurance, MR-4), and ir_06 (government safety nets, MR-5). ir_06's paycheck tie-in also reinforces EI-2."
        ),

        JSWorldMapping(
            worldID: "adulting_basics",
            worldName: "Adulting 101",
            primaryStandardIDs: ["CD-6", "EI-3"],
            partialStandardIDs: ["CD-3", "CD-4", "CD-1", "SS-5", "MR-3"],
            gapStandardIDs: [],
            notes: "ab_04 (FAFSA and Student Loans) is the primary CD-6 coverage and ab_05 (College vs Trade School) closes EI-3 with education-ROI math. ab_03 (Credit at 18) reinforces CD-3 credit building; ab_02 (BNPL Traps) reinforces CD-4 debt consequences. ab_01 covers leases and tenant rights. ab_06 (Your First Car) reinforces CD-1 (auto loan APR and total-cost math), SS-5 (cost-benefit analysis of a major purchase), and MR-3 (teen auto insurance premium factors)."
        ),

        JSWorldMapping(
            worldID: "money_mindset",
            worldName: "Money Mindset",
            primaryStandardIDs: ["FDM-1", "FDM-2", "FDM-3", "FDM-4"],
            partialStandardIDs: ["SS-4", "SS-5", "SS-6", "CD-5", "MR-1"],
            gapStandardIDs: [],
            notes: "Behavioral finance and goal-setting are strong, and the former FDM gaps are closed: mm_08 (How the Economy Affects Your Money, FDM-2), mm_09 (Build Your Financial Plan, FDM-3), and mm_10 (Finding Trustworthy Financial Info, FDM-4). mm_07 (Know Your Consumer Rights) supports SS-6 and CD-5. mm_11 (The House Always Wins) covers gambling, sports betting, and loot boxes under FDM-1's bias framework and reinforces MR-1 risk concepts."
        )
    ]

    static func mapping(for worldID: String) -> JSWorldMapping? {
        all.first(where: { $0.worldID == worldID })
    }
}

// ---------------------------------------------------------------------------
// MARK: - Standard Tracker (integrates with EcilyUser progress)
// ---------------------------------------------------------------------------

struct JSStandardTracker {

    /// Lesson IDs of type `.challenge` across the shipped curriculum
    /// (currently bc_08, ws_10, tt_08 — only 3 of the 10 worlds ship one).
    private static let challengeLessonIDs: Set<String> = Set(
        Curriculum.worlds.flatMap { world in
            world.lessons.filter { $0.type == .challenge }.map(\.id)
        }
    )

    /// Derive mastery level from completed lesson IDs for a given standard.
    ///
    /// MASTERY RULE
    /// ------------
    /// Only 3 of the 10 worlds ship a challenge lesson, so requiring a
    /// challenge pass for every standard would make `.mastered` structurally
    /// unreachable for most of the catalogue. The rule is therefore split:
    ///
    /// 1. CHALLENGE PATH — if the standard's covering lessons include a
    ///    challenge lesson, mastery = all covering lessons completed AND a
    ///    score of 90%+ on at least one of them (the challenge being the
    ///    expected source of that score).
    /// 2. EQUIVALENT PATH — if no covering lesson is a challenge, mastery =
    ///    all covering lessons completed AND the average recorded assessment
    ///    score across those lessons is 90%+ (at least one score required).
    ///
    /// Both paths keep the same 90% bar; the equivalent path just sources it
    /// from quiz/assessment averages instead of a challenge that doesn't exist.
    static func masteryLevel(
        for standard: JSStandard,
        completedLessons: [String],
        assessmentScores: [String: Double]  // lessonID -> score 0-1
    ) -> JSMasteryLevel {

        let covered = standard.coveringLessonIDs.filter { completedLessons.contains($0) }

        guard !covered.isEmpty else { return .notStarted }

        if covered.count == 1 && standard.coveringLessonIDs.count > 1 {
            return .introduced
        }

        let scores = covered.compactMap { assessmentScores[$0] }
        let hasProficientScore = scores.contains { $0 >= 0.8 }
        let allCovered = covered.count >= standard.coveringLessonIDs.count

        let isMastered: Bool
        if standard.coveringLessonIDs.contains(where: { challengeLessonIDs.contains($0) }) {
            // Challenge path: 90%+ on a covering lesson (challenge included).
            isMastered = allCovered && scores.contains { $0 >= 0.9 }
        } else {
            // Equivalent path: quiz/assessment average of 90%+ across the
            // completed covering lessons, with at least one recorded score.
            let average = scores.isEmpty ? 0 : scores.reduce(0, +) / Double(scores.count)
            isMastered = allCovered && !scores.isEmpty && average >= 0.9
        }

        if isMastered { return .mastered }
        if allCovered && hasProficientScore { return .proficient }
        if allCovered { return .developing }
        return .introduced
    }

    /// Full progress snapshot for all standards given current user state
    static func allProgress(
        completedLessons: [String],
        assessmentScores: [String: Double]
    ) -> [JSStudentProgress] {
        JumpStartStandards.allStandards.map { standard in
            JSStudentProgress(
                standardID: standard.id,
                masteryLevel: masteryLevel(
                    for: standard,
                    completedLessons: completedLessons,
                    assessmentScores: assessmentScores
                ),
                completedLessonIDs: standard.coveringLessonIDs.filter { completedLessons.contains($0) },
                lastAssessmentScore: standard.coveringLessonIDs.compactMap { assessmentScores[$0] }.max(),
                assessmentType: nil,
                completedAt: nil
            )
        }
    }
}

// ---------------------------------------------------------------------------
// MARK: - Array Deduplication Helper
// ---------------------------------------------------------------------------

private extension Array where Element: Equatable {
    func removingDuplicates() -> [Element] {
        var seen: [Element] = []
        return filter { element in
            guard !seen.contains(element) else { return false }
            seen.append(element)
            return true
        }
    }
}
