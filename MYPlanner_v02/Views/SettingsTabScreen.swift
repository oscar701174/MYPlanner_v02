//
//  SettingsTabScreen.swift
//  MYPlanner_v02
//
//  Settings screen accessible from Tab Bar
//  Unlike SettingsScreen, this doesn't have a close button and includes TabBar
//

import SwiftUI
import SwiftData

struct SettingsTabScreen: View {
    @Binding var selectedTab: Tab
    @Environment(\.modelContext) private var modelContext

    // AI Service Settings
    @AppStorage("selectedAIProvider") private var selectedProviderRaw: String = AIServiceProvider.alan.rawValue
    @State private var apiKey: String = ""

    // Notification Settings
    @AppStorage("practiceReminderEnabled") private var practiceReminderEnabled = false
    @AppStorage("dailyGoalEnabled") private var dailyGoalEnabled = false
    @AppStorage("reminderTimeInterval") private var reminderTimeInterval: Double = 32400 // 9:00 AM

    // Clear Data Result
    @State private var showClearDataResult = false
    @State private var clearDataSuccess = false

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
                // Fixed Header
                HStack {
                    Text("Settings")
                        .font(.appTitle)
                        .foregroundColor(.textPrimary)

                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 12)
                .background(Color.appBackground)

                // Content
                ScrollView {
                    VStack(spacing: 24) {
                        ProfileSectionView()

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

                // Tab Bar
                TabBarView(
                    selectedTab: $selectedTab,
                    accessibilityID: "settings_tab_bar"
                )
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            loadAPIKey()
        }
        .alert(
            clearDataSuccess ? "삭제 완료" : "삭제 실패",
            isPresented: $showClearDataResult
        ) {
            Button("확인", role: .cancel) { }
        } message: {
            Text(clearDataSuccess
                 ? "모든 데이터가 성공적으로 삭제되었습니다."
                 : "데이터 삭제 중 오류가 발생했습니다. 다시 시도해 주세요.")
        }
    }

    private func loadAPIKey() {
        let provider = AIServiceProvider(rawValue: selectedProviderRaw) ?? .alan
        apiKey = UserDefaults.standard.string(forKey: "apiKey_\(provider.rawValue)") ?? ""
    }

    private func clearAllData() {
        do {
            // Delete all SwiftData models
            try modelContext.delete(model: Word.self)
            try modelContext.delete(model: PracticeSession.self)
            try modelContext.delete(model: Schedule.self)
            try modelContext.delete(model: Expression.self)
            try modelContext.delete(model: PracticeRecord.self)
            try modelContext.delete(model: CustomCategory.self)

            // Reset settings (preserve onboarding status and user name)
            selectedProviderRaw = AIServiceProvider.alan.rawValue
            practiceReminderEnabled = false
            dailyGoalEnabled = false
            reminderTimeInterval = 32400

            // Clear API keys
            for provider in AIServiceProvider.allCases {
                UserDefaults.standard.removeObject(forKey: "apiKey_\(provider.rawValue)")
            }
            apiKey = ""

            // Re-initialize default categories
            let categoryService = CategoryService(modelContext: modelContext)
            categoryService.initializeDefaultCategories()

            print("✅ All data cleared successfully")
            clearDataSuccess = true
            showClearDataResult = true
        } catch {
            print("❌ Failed to clear data: \(error)")
            clearDataSuccess = false
            showClearDataResult = true
        }
    }
}

#Preview {
    SettingsTabScreen(selectedTab: .constant(.settings))
        .modelContainer(for: [Word.self, PracticeSession.self, CustomCategory.self], inMemory: true)
}
