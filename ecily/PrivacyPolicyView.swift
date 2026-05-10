//
//  PrivacyPolicyView.swift
//  ecily
//
//  Covers: what data is collected, why, how long it's kept,
//  and full Terms of Service — effective May 2026.

import SwiftUI

// MARK: - Shared shell

private struct LegalShell<Content: View>: View {
    let navTitle: String
    @Environment(\.dismiss) private var dismiss
    @ViewBuilder let content: () -> Content

    var body: some View {
        NavigationStack {
            ZStack {
                EcilyDesign.Colors.darkBase.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: EcilyDesign.Spacing.md) {
                        content()
                        Text("Last updated: May 2026")
                            .font(EcilyDesign.Fonts.body(12))
                            .foregroundColor(.white.opacity(0.25))
                            .frame(maxWidth: .infinity)
                            .padding(.bottom, EcilyDesign.Spacing.xl)
                    }
                    .padding(EcilyDesign.Spacing.md)
                }
            }
            .navigationTitle(navTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(EcilyDesign.Colors.darkSurface, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(EcilyDesign.Colors.gold)
                }
            }
        }
    }
}

// MARK: - Section card

private struct LegalCard: View {
    let title: String
    let text: String
    var accentColor: Color = EcilyDesign.Colors.gold

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(EcilyDesign.Fonts.display(15))
                .foregroundColor(accentColor)
            Text(text)
                .font(EcilyDesign.Fonts.body(14))
                .foregroundColor(.white.opacity(0.78))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(EcilyDesign.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .fill(EcilyDesign.Colors.darkCard)
                .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                    .stroke(EcilyDesign.Colors.darkBorder, lineWidth: 1))
        )
    }
}

// MARK: - Data collection row

private struct DataRow: View {
    let icon: String
    let category: String
    let examples: String
    let why: String
    let retention: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.gold)
                    .frame(width: 22)
                Text(category)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 8)

            Divider().background(EcilyDesign.Colors.darkBorder.opacity(0.5))

            DataSubrow(label: "What", value: examples)
            DataSubrow(label: "Why", value: why)
            DataSubrow(label: "Kept for", value: retention, highlight: true)
        }
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .fill(EcilyDesign.Colors.darkCard)
                .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                    .stroke(EcilyDesign.Colors.darkBorder, lineWidth: 1))
        )
    }
}

private struct DataSubrow: View {
    let label: String
    let value: String
    var highlight = false

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label.uppercased())
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.3))
            Text(value)
                .font(.system(size: 13, design: .rounded))
                .foregroundColor(highlight ? EcilyDesign.Colors.budgetTeal : .white.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        Divider().background(EcilyDesign.Colors.darkBorder.opacity(0.25))
    }
}

// MARK: - Privacy Policy

struct PrivacyPolicyView: View {
    var body: some View {
        LegalShell(navTitle: "Privacy Policy") {
            // Intro
            LegalCard(
                title: "Our Commitment",
                text: "Ecily collects only what is needed to run the app. We never sell your data, never use it for advertising, and never share it without your knowledge. This policy explains exactly what we collect, why, and how long we keep it."
            )

            // Section header
            Text("Data We Collect")
                .font(.system(size: 17, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .padding(.top, 6)
                .padding(.horizontal, 4)

            DataRow(
                icon: "person.fill",
                category: "Account Information",
                examples: "Name, email address",
                why: "To create your account and identify you across devices. Email is used for account recovery and critical security notices only.",
                retention: "Kept until you delete your account, then purged within 30 days."
            )
            DataRow(
                icon: "slider.horizontal.3",
                category: "Onboarding Profile",
                examples: "Age, US state, money situation, financial goals, explanation style, birthday (optional)",
                why: "To personalize lesson content, tone, and difficulty. Your state is used to display accurate local tax rates and minimum wage. Your age group determines which Jump$tart standards apply to you.",
                retention: "Kept until you update your profile settings or delete your account."
            )
            DataRow(
                icon: "chart.bar.fill",
                category: "Learning Progress",
                examples: "Completed lessons, quiz scores, XP, Ecily Coins, streak, world progress, last active date",
                why: "To track your progress, award achievements, maintain your streak, and (for students) share class-level completion data with your teacher.",
                retention: "Kept for the lifetime of your account. Exported on request within 30 days."
            )
            DataRow(
                icon: "person.3.fill",
                category: "Classroom Data",
                examples: "Enrolled class code, teacher name, student list (teacher only)",
                why: "Students: to link your account to a teacher dashboard. Teachers: to display your class roster and Jump$tart curriculum coverage.",
                retention: "Removed immediately when you leave a class. Deleted with account."
            )
            DataRow(
                icon: "chart.line.uptrend.xyaxis",
                category: "Paper Trading Activity",
                examples: "Simulated trades, portfolio value, watchlist tickers",
                why: "To simulate a realistic investing experience. No real money is ever involved.",
                retention: "Kept for the lifetime of your account. Deleted with account."
            )
            DataRow(
                icon: "bubble.left.and.bubble.right.fill",
                category: "AI Coach Conversations",
                examples: "Messages you send to Cily",
                why: "Sent to Groq's API to generate responses. Ecily sends your age group and goals for context.",
                retention: "NOT stored by Ecily after the response is returned. Groq's privacy policy applies (groq.com/privacy)."
            )
            DataRow(
                icon: "iphone",
                category: "Device & Usage Data",
                examples: "Device model, OS version, crash logs, feature usage",
                why: "To fix bugs and improve performance. All analytics are aggregated and anonymized.",
                retention: "Crash logs kept 90 days. Anonymized aggregates kept up to 2 years."
            )
            DataRow(
                icon: "bell.fill",
                category: "Push Notification Token",
                examples: "APNs device token",
                why: "To send streak reminders and learning nudges, only if you grant permission.",
                retention: "Refreshed automatically. Removed on account deletion or notification opt-out."
            )

            // Sharing
            Text("How We Share Data")
                .font(.system(size: 17, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .padding(.top, 6)
                .padding(.horizontal, 4)

            LegalCard(
                title: "Teachers",
                text: "If you are a student in a classroom, your teacher can see: your name, lesson completion %, XP level, streak count, and which Jump$tart standards you have completed. Your AI coach conversations, money situation, and personal financial goals are NEVER visible to teachers."
            )
            LegalCard(
                title: "Service Providers",
                text: "Firebase (Google) stores your account and progress data. Groq Inc. processes AI coach messages. Both are bound by data processing agreements and prohibited from using your data for any other purpose. We do not share data with anyone else."
            )
            LegalCard(
                title: "Legal Requirements",
                text: "We may disclose data if required by law, valid court order, or to protect the safety of our users or the public. We will notify you of such disclosures where legally permitted."
            )

            // Rights
            Text("Your Rights")
                .font(.system(size: 17, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .padding(.top, 6)
                .padding(.horizontal, 4)

            LegalCard(
                title: "Access & Export",
                text: "Request a full copy of your personal data by emailing privacy@ecily.app. We respond within 30 days.",
                accentColor: EcilyDesign.Colors.xpBlue
            )
            LegalCard(
                title: "Correction",
                text: "Update your name, state, age, goals, or explanation style at any time in Settings.",
                accentColor: EcilyDesign.Colors.xpBlue
            )
            LegalCard(
                title: "Deletion",
                text: "Delete your account from Settings -> Account -> Delete Account. All personal data is permanently removed from our systems within 30 days. Anonymized aggregate analytics (not linked to you) may be retained.",
                accentColor: EcilyDesign.Colors.error
            )
            LegalCard(
                title: "Children (COPPA)",
                text: "Ecily is designed for users 13 and older. We do not knowingly collect data from children under 13. Parents can request deletion of any under-13 account by emailing privacy@ecily.app.",
                accentColor: EcilyDesign.Colors.warning
            )
            LegalCard(
                title: "California (CCPA) / EU/UK (GDPR)",
                text: "You have the right to know, access, correct, and delete your data. We do not sell data. EU/UK users may contact our DPO at dpo@ecily.app for erasure or portability requests.",
                accentColor: EcilyDesign.Colors.budgetTeal
            )

            LegalCard(
                title: "Security",
                text: "All data is encrypted in transit (TLS 1.3) and at rest (AES-256 via Firebase). Access to user data is restricted to authorized Ecily engineers on a strict need-to-know basis."
            )
            LegalCard(
                title: "Contact",
                text: "Privacy questions: privacy@ecily.app\nEcily Inc., 1234 Finance Blvd, Wilmington, DE 19801"
            )
        }
    }
}

// MARK: - Terms of Service

struct TermsOfServiceView: View {
    var body: some View {
        LegalShell(navTitle: "Terms of Service") {
            LegalCard(
                title: "1. Acceptance",
                text: "By creating an account or using Ecily you agree to these Terms. If you are under 13, a parent or legal guardian must agree on your behalf. If you do not agree, do not use the App."
            )
            LegalCard(
                title: "2. Eligibility",
                text: "Ecily is designed for users aged 13 and older. Students under 18 must have parental consent. Teachers must use a verified email and may not share classroom codes outside their enrolled class."
            )
            LegalCard(
                title: "3. Educational Content Only",
                text: "All financial information in Ecily is for educational purposes only. Nothing constitutes financial, investment, tax, or legal advice. Paper trading is simulated with virtual money only -- no real money is ever used or at risk."
            )
            LegalCard(
                title: "4. Account Responsibility",
                text: "You are responsible for keeping your login credentials secure. Do not share your account. Report unauthorized access to support@ecily.app. We are not liable for losses resulting from unauthorized account use."
            )
            LegalCard(
                title: "5. Acceptable Use",
                text: "You agree not to: (a) reverse-engineer or scrape the App; (b) access another user's account or data; (c) post harmful or misleading content; (d) use automated tools to interact with the App; or (e) violate any applicable law."
            )
            LegalCard(
                title: "6. AI Coach Disclaimer",
                text: "The Cily AI coach provides general financial education only. It is not a licensed financial advisor. Do not make real financial decisions based solely on Cily's responses. Always verify with a qualified professional."
            )
            LegalCard(
                title: "7. Ecily Coins",
                text: "Ecily Coins (EC) are virtual, have no real-world monetary value, cannot be exchanged for real money, and are non-transferable. We may modify or discontinue virtual currency at any time."
            )
            LegalCard(
                title: "8. Classroom Features",
                text: "Teachers are responsible for appropriate use within their class. Student progress data is visible to the assigned teacher only. Classroom codes must not be posted publicly or shared outside the enrolled class."
            )
            LegalCard(
                title: "9. Intellectual Property",
                text: "All content, branding, curriculum, and code in Ecily is owned by or licensed to Ecily Inc. You may not copy, distribute, or create derivative works without written permission."
            )
            LegalCard(
                title: "10. Limitation of Liability",
                text: "Ecily is provided 'as is.' We do not guarantee uninterrupted or error-free access. To the fullest extent permitted by law, Ecily Inc. is not liable for indirect, incidental, or consequential damages from your use of the App.",
                accentColor: EcilyDesign.Colors.warning
            )
            LegalCard(
                title: "11. Termination",
                text: "We may suspend or terminate your account for violations of these Terms. You may delete your account at any time from Settings -> Account -> Delete Account. All personal data is permanently removed within 30 days.",
                accentColor: EcilyDesign.Colors.error
            )
            LegalCard(
                title: "12. Changes to Terms",
                text: "We may update these Terms. We will notify you via in-app notification at least 7 days before material changes take effect. Continued use after changes constitutes acceptance."
            )
            LegalCard(
                title: "13. Governing Law",
                text: "These Terms are governed by the laws of the State of Delaware, United States. Disputes will be resolved by binding arbitration under AAA rules, with a waiver of class-action rights."
            )
            LegalCard(
                title: "14. Contact",
                text: "Questions? Email legal@ecily.app or write to Ecily Inc., 1234 Finance Blvd, Wilmington, DE 19801."
            )
        }
    }
}
