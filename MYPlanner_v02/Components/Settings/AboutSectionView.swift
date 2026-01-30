//
//  AboutSectionView.swift
//  MYPlanner_v02
//
//  Settings section for app information and links
//

import SwiftUI

struct AboutSectionView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("About")
                .font(.appSubheading)
                .foregroundColor(.textPrimary)
                .accessibilityIdentifier(SettingsScreenIdentifiers.aboutTitle)

            VStack(spacing: 0) {
                // Version Info
                HStack {
                    Text("Version")
                        .font(.appBody)
                        .foregroundColor(.textPrimary)

                    Spacer()

                    Text(appVersion)
                        .font(.appBody)
                        .foregroundColor(.textMuted)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .accessibilityIdentifier(SettingsScreenIdentifiers.versionLabel)

                Divider()
                    .background(Color.strokeDark)

                // Privacy Policy
                LinkRow(
                    title: "Privacy Policy",
                    icon: "lock.shield",
                    accessibilityID: SettingsScreenIdentifiers.privacyPolicyButton,
                    action: openPrivacyPolicy
                )

                Divider()
                    .background(Color.strokeDark)

                // Terms of Service
                LinkRow(
                    title: "Terms of Service",
                    icon: "doc.text",
                    accessibilityID: SettingsScreenIdentifiers.termsButton,
                    action: openTerms
                )

                Divider()
                    .background(Color.strokeDark)

                // Send Feedback
                LinkRow(
                    title: "Send Feedback",
                    icon: "envelope",
                    accessibilityID: SettingsScreenIdentifiers.feedbackButton,
                    action: openFeedback
                )
            }
            .background(Color.cardBackground)
            .cornerRadius(12)
        }
        .padding(16)
        .background(Color.strokeDark.opacity(0.3))
        .cornerRadius(16)
        .accessibilityIdentifier(SettingsScreenIdentifiers.aboutSection)
    }

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    private func openPrivacyPolicy() {
        if let url = URL(string: "https://example.com/privacy") {
            UIApplication.shared.open(url)
        }
    }

    private func openTerms() {
        if let url = URL(string: "https://example.com/terms") {
            UIApplication.shared.open(url)
        }
    }

    private func openFeedback() {
        if let url = URL(string: "mailto:feedback@myplanner.app") {
            UIApplication.shared.open(url)
        }
    }
}

private struct LinkRow: View {
    let title: String
    let icon: String
    let accessibilityID: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.accentCyan)
                    .frame(width: 24)

                Text(title)
                    .font(.appBody)
                    .foregroundColor(.textPrimary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.textMuted)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .accessibilityIdentifier(accessibilityID)
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()
        AboutSectionView()
            .padding()
    }
    .preferredColorScheme(.dark)
}
