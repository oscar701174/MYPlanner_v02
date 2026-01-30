//
//  HomeScreen.swift
//  MYPlanner_v02
//
//  Main home screen view
//

import SwiftUI

struct HomeScreen: View {
    @Binding var selectedTab: Tab
    @State private var showPracticeScreen = false
    @State private var showCalendarScreen = false
    @State private var showMyWordsScreen = false

    // User name (can be dynamic)
    let userName: String = "Oscar"

    var body: some View {
        ZStack {
            // Background
            Color.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Status Bar
                StatusBarView()
                    .accessibilityIdentifier(HomeScreenIdentifiers.statusBar)

                // Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        // Title
                        Text("Home")
                            .font(.appSubheading)
                            .foregroundColor(.textPrimary)
                            .accessibilityIdentifier(HomeScreenIdentifiers.titleLabel)

                        // Greeting
                        Text(greetingText)
                            .font(.appTitle)
                            .foregroundColor(.textPrimary)
                            .accessibilityIdentifier(HomeScreenIdentifiers.greetingLabel)

                        // Subtitle
                        Text("Today's expressions")
                            .font(.appHeading)
                            .foregroundColor(.textSecondary)
                            .padding(.bottom, 8)
                            .accessibilityIdentifier(HomeScreenIdentifiers.subtitleLabel)

                        // Expression Card
                        ExpressionCardView {
                            showPracticeScreen = true
                        }
                        .accessibilityIdentifier(HomeScreenIdentifiers.expressionCard)

                        // Calendar Section
                        SectionRowView(
                            icon: "📅",
                            title: "Calendar",
                            accessibilityID: HomeScreenIdentifiers.calendarSection,
                            action: { showCalendarScreen = true }
                        )

                        // Words Section
                        SectionRowView(
                            icon: "📝",
                            title: "Words",
                            accessibilityID: HomeScreenIdentifiers.wordsSection,
                            action: { showMyWordsScreen = true }
                        )

                        Spacer()
                            .frame(height: 100)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                }

                Spacer()

                // Tab Bar
                TabBarView(
                    selectedTab: $selectedTab,
                    accessibilityID: HomeScreenIdentifiers.tabBar
                )
            }
        }
        .accessibilityIdentifier(HomeScreenIdentifiers.screenContainer)
        .fullScreenCover(isPresented: $showPracticeScreen) {
            PracticeScreen(selectedTab: $selectedTab)
        }
        .fullScreenCover(isPresented: $showCalendarScreen) {
            CalendarScreen()
        }
        .fullScreenCover(isPresented: $showMyWordsScreen) {
            MyWordsScreen()
        }
    }

    // MARK: - Computed Properties

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let greeting: String

        switch hour {
        case 0..<12:
            greeting = "Good morning"
        case 12..<17:
            greeting = "Good afternoon"
        default:
            greeting = "Good evening"
        }

        return "\(greeting), \(userName) 👋"
    }
}

#Preview {
    HomeScreen(selectedTab: .constant(.home))
}
