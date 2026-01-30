//
//  DangerZoneSectionView.swift
//  MYPlanner_v02
//
//  Settings section for data management and destructive actions
//

import SwiftUI

struct DangerZoneSectionView: View {
    @State private var showClearDataAlert = false
    var onClearData: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Data Management")
                .font(.appSubheading)
                .foregroundColor(.textPrimary)
                .accessibilityIdentifier(SettingsScreenIdentifiers.dangerZoneTitle)

            VStack(spacing: 0) {
                Button {
                    showClearDataAlert = true
                } label: {
                    HStack {
                        Image(systemName: "trash")
                            .foregroundColor(.accentRed)
                            .frame(width: 24)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Clear Local Data")
                                .font(.appBody)
                                .foregroundColor(.accentRed)

                            Text("Delete all saved words and practice history")
                                .font(.appSmall)
                                .foregroundColor(.textMuted)
                        }

                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                }
                .accessibilityIdentifier(SettingsScreenIdentifiers.clearDataButton)
            }
            .background(Color.cardBackground)
            .cornerRadius(12)
        }
        .padding(16)
        .background(Color.accentRed.opacity(0.1))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.accentRed.opacity(0.3), lineWidth: 1)
        )
        .accessibilityIdentifier(SettingsScreenIdentifiers.dangerZoneSection)
        .alert("Clear All Data?", isPresented: $showClearDataAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Clear Data", role: .destructive) {
                onClearData()
            }
            .accessibilityIdentifier(SettingsScreenIdentifiers.clearDataConfirmation)
        } message: {
            Text("This will permanently delete all your saved words, practice history, and settings. This action cannot be undone.")
        }
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()
        DangerZoneSectionView(onClearData: {})
            .padding()
    }
    .preferredColorScheme(.dark)
}
