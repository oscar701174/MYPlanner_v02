//
//  SettingsScreen.swift
//  MYPlanner_v02
//
//  Settings screen for app configuration
//

import SwiftUI
import SwiftData

struct SettingsScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    // AI Service Settings
    // 기본 Provider를 Alan으로 설정 (기존 KDT API 사용)
    @AppStorage("selectedAIProvider") private var selectedProviderRaw: String = AIServiceProvider.alan.rawValue
    @State private var apiKey: String = ""

    // Notification Settings
    @AppStorage("practiceReminderEnabled") private var practiceReminderEnabled = false
    @AppStorage("dailyGoalEnabled") private var dailyGoalEnabled = false
    @AppStorage("reminderTimeInterval") private var reminderTimeInterval: Double = 32400 // 9:00 AM

    private var selectedProvider: Binding<AIServiceProvider> {
        Binding(
            get: { AIServiceProvider(rawValue: selectedProviderRaw) ?? .alan },
            set: { selectedProviderRaw = $0.rawValue }
        )
    }

    private var reminderTime: Binding<Date> {
        Binding(
            get: {
                Calendar.current.startOfDay(for: Date()).addingTimeInterval(reminderTimeInterval)
            },
            set: { newDate in
                let components = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                reminderTimeInterval = Double((components.hour ?? 9) * 3600 + (components.minute ?? 0) * 60)
            }
        )
    }

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                headerView

                // Content
                ScrollView {
                    VStack(spacing: 24) {
                        AIServiceSectionView(
                            selectedProvider: selectedProvider,
                            apiKey: $apiKey
                        )

                        VoiceSectionView()

                        CategorySectionView()

                        NotificationsSectionView(
                            practiceReminderEnabled: $practiceReminderEnabled,
                            dailyGoalEnabled: $dailyGoalEnabled,
                            reminderTime: reminderTime
                        )

                        AboutSectionView()

                        DangerZoneSectionView(onClearData: clearAllData)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 32)
                }
            }
        }
        .preferredColorScheme(.dark)
        .accessibilityIdentifier(SettingsScreenIdentifiers.screenContainer)
        .onAppear {
            loadAPIKey()
        }
    }

    private var headerView: some View {
        ZStack {
            Text("Settings")
                .font(.appHeading)
                .foregroundColor(.textPrimary)
                .accessibilityIdentifier(SettingsScreenIdentifiers.titleLabel)

            HStack {
                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.textSecondary)
                        .frame(width: 32, height: 32)
                        .background(Color.cardBackground)
                        .clipShape(Circle())
                }
                .accessibilityIdentifier(SettingsScreenIdentifiers.closeButton)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func loadAPIKey() {
        let provider = AIServiceProvider(rawValue: selectedProviderRaw) ?? .alan
        apiKey = UserDefaults.standard.string(forKey: "apiKey_\(provider.rawValue)") ?? ""
    }

    private func clearAllData() {
        do {
            try modelContext.delete(model: Word.self)
            try modelContext.delete(model: PracticeSession.self)

            // Clear UserDefaults
            let domain = Bundle.main.bundleIdentifier!
            UserDefaults.standard.removePersistentDomain(forName: domain)

            // Reset to defaults
            selectedProviderRaw = AIServiceProvider.alan.rawValue
            practiceReminderEnabled = false
            dailyGoalEnabled = false
            reminderTimeInterval = 32400

            apiKey = ""
        } catch {
            print("Failed to clear data: \(error)")
        }
    }
}

#Preview {
    SettingsScreen()
        .modelContainer(for: [Word.self, PracticeSession.self], inMemory: true)
}
