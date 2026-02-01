//
//  OnboardingScreen.swift
//  MYPlanner_v02
//
//  Onboarding screen for first-time app launch
//  Collects user name with welcoming avatar display
//

import SwiftUI

struct OnboardingScreen: View {
    @AppStorage("userName") private var userName: String = ""
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false

    @State private var inputName: String = ""
    @State private var currentStep: OnboardingStep = .welcome
    @FocusState private var isNameFieldFocused: Bool

    enum OnboardingStep {
        case welcome
        case nameInput
    }

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.appBackground, Color(hex: "0A1628")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Content based on step
                switch currentStep {
                case .welcome:
                    welcomeContent
                case .nameInput:
                    nameInputContent
                }

                Spacer()

                // Bottom button
                bottomButton
                    .padding(.horizontal, 24)
                    .padding(.bottom, 48)
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Welcome Content

    private var welcomeContent: some View {
        VStack(spacing: 32) {
            // App Icon / Logo
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.accentCyan.opacity(0.3), Color.accentMint.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 160, height: 160)

                Image(systemName: "waveform.circle.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.accentCyan, Color.accentMint],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            VStack(spacing: 16) {
                Text("Welcome to")
                    .font(.appHeading)
                    .foregroundColor(.textSecondary)

                Text("MYPlanner")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.accentCyan, Color.accentMint],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Text("Your personal English pronunciation\npractice companion")
                    .font(.appBody)
                    .foregroundColor(.textMuted)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Name Input Content

    private var nameInputContent: some View {
        VStack(spacing: 40) {
            // Avatar
            avatarView

            VStack(spacing: 16) {
                Text("What should we call you?")
                    .font(.appTitle)
                    .foregroundColor(.textPrimary)

                Text("This helps personalize your experience")
                    .font(.appBody)
                    .foregroundColor(.textMuted)
            }

            // Name Input Field
            VStack(spacing: 12) {
                TextField("Enter your name", text: $inputName)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 16)
                    .padding(.horizontal, 24)
                    .background(Color.cardBackground)
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                isNameFieldFocused ? Color.accentCyan : Color.strokeDark,
                                lineWidth: isNameFieldFocused ? 2 : 1
                            )
                    )
                    .focused($isNameFieldFocused)

                Text("You can change this later in Settings")
                    .font(.appSmall)
                    .foregroundColor(.textMuted)
            }
            .padding(.horizontal, 24)
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Avatar View

    private var avatarView: some View {
        ZStack {
            // Outer glow
            Circle()
                .fill(Color.accentCyan.opacity(0.1))
                .frame(width: 160, height: 160)

            // Avatar circle
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "1B3A5C"), Color(hex: "24324A")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 120, height: 120)
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color.accentCyan, Color.accentMint],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                )

            // Avatar icon or initial
            if inputName.isEmpty {
                Image(systemName: "person.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.accentCyan, Color.accentMint],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            } else {
                Text(String(inputName.prefix(1)).uppercased())
                    .font(.system(size: 48, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.accentCyan, Color.accentMint],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
        }
    }

    // MARK: - Bottom Button

    private var bottomButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.3)) {
                switch currentStep {
                case .welcome:
                    currentStep = .nameInput
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        isNameFieldFocused = true
                    }
                case .nameInput:
                    completeOnboarding()
                }
            }
        } label: {
            HStack(spacing: 8) {
                Text(buttonTitle)
                    .font(.appButton)

                Image(systemName: currentStep == .welcome ? "arrow.right" : "checkmark")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(.appBackground)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                LinearGradient(
                    colors: isButtonEnabled ? [Color.accentCyan, Color.accentMint] : [Color.textMuted, Color.textMuted],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(16)
        }
        .disabled(!isButtonEnabled)
    }

    private var buttonTitle: String {
        switch currentStep {
        case .welcome:
            return "Get Started"
        case .nameInput:
            return "Continue"
        }
    }

    private var isButtonEnabled: Bool {
        switch currentStep {
        case .welcome:
            return true
        case .nameInput:
            return !inputName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    // MARK: - Actions

    private func completeOnboarding() {
        userName = inputName.trimmingCharacters(in: .whitespacesAndNewlines)
        hasCompletedOnboarding = true
    }
}

#Preview {
    OnboardingScreen()
}
