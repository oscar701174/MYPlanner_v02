//
//  AIServiceSectionView.swift
//  MYPlanner_v02
//
//  Settings section for AI service provider configuration
//

import SwiftUI

struct AIServiceSectionView: View {
    @Binding var selectedProvider: AIServiceProvider
    @Binding var apiKey: String
    @State private var showAPIKey = false
    @State private var connectionStatus: ConnectionStatus = .idle

    enum ConnectionStatus: Equatable {
        case idle
        case testing
        case success
        case failed(String)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("AI Service")
                .font(.appSubheading)
                .foregroundColor(.textPrimary)
                .accessibilityIdentifier(SettingsScreenIdentifiers.aiServiceTitle)

            VStack(spacing: 12) {
                // Provider Picker
                HStack {
                    Text("Provider")
                        .font(.appBody)
                        .foregroundColor(.textSecondary)

                    Spacer()

                    Picker("Provider", selection: $selectedProvider) {
                        ForEach(AIServiceProvider.allCases) { provider in
                            Text(provider.displayName)
                                .tag(provider)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(.accentCyan)
                    .accessibilityIdentifier(SettingsScreenIdentifiers.providerPicker)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.cardBackground)
                .cornerRadius(12)

                // Provider Description
                Text(selectedProvider.description)
                    .font(.appSmall)
                    .foregroundColor(.textMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)

                // API Key Field (only if required)
                if selectedProvider.requiresAPIKey {
                    VStack(spacing: 12) {
                        HStack(spacing: 12) {
                            if showAPIKey {
                                TextField(selectedProvider.apiKeyPlaceholder, text: $apiKey)
                                    .font(.appBody)
                                    .foregroundColor(.textPrimary)
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                            } else {
                                SecureField(selectedProvider.apiKeyPlaceholder, text: $apiKey)
                                    .font(.appBody)
                                    .foregroundColor(.textPrimary)
                            }

                            Button {
                                showAPIKey.toggle()
                            } label: {
                                Image(systemName: showAPIKey ? "eye.slash.fill" : "eye.fill")
                                    .foregroundColor(.textMuted)
                            }
                            .accessibilityIdentifier(SettingsScreenIdentifiers.apiKeyToggle)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.cardBackground)
                        .cornerRadius(12)
                        .accessibilityIdentifier(SettingsScreenIdentifiers.apiKeyField)

                        // Action Buttons
                        HStack(spacing: 12) {
                            Button {
                                saveAPIKey()
                            } label: {
                                Text("Save")
                                    .font(.appBodyMedium)
                                    .foregroundColor(.appBackground)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color.accentCyan)
                                    .cornerRadius(8)
                            }
                            .accessibilityIdentifier(SettingsScreenIdentifiers.saveKeyButton)

                            Button {
                                testConnection()
                            } label: {
                                HStack(spacing: 6) {
                                    if connectionStatus == .testing {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .accentCyan))
                                            .scaleEffect(0.8)
                                    }
                                    Text(connectionStatus == .testing ? "Testing..." : "Test Connection")
                                        .font(.appBodyMedium)
                                }
                                .foregroundColor(.accentCyan)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.cardBackground)
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.accentCyan, lineWidth: 1)
                                )
                            }
                            .disabled(apiKey.isEmpty || connectionStatus == .testing)
                            .opacity(apiKey.isEmpty ? 0.5 : 1)
                            .accessibilityIdentifier(SettingsScreenIdentifiers.testConnectionButton)
                        }

                        // Connection Status
                        if connectionStatus != .idle && connectionStatus != .testing {
                            HStack(spacing: 8) {
                                Image(systemName: connectionStatus == .success ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .foregroundColor(connectionStatus == .success ? .accentMint : .accentRed)

                                Text(statusMessage)
                                    .font(.appSmall)
                                    .foregroundColor(connectionStatus == .success ? .accentMint : .accentRed)

                                Spacer()
                            }
                            .padding(.horizontal, 4)
                            .accessibilityIdentifier(SettingsScreenIdentifiers.connectionStatus)
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(Color.strokeDark.opacity(0.3))
        .cornerRadius(16)
        .accessibilityIdentifier(SettingsScreenIdentifiers.aiServiceSection)
    }

    private var statusMessage: String {
        switch connectionStatus {
        case .success:
            return "Connection successful!"
        case .failed(let message):
            return message
        default:
            return ""
        }
    }

    private func saveAPIKey() {
        UserDefaults.standard.set(apiKey, forKey: "apiKey_\(selectedProvider.rawValue)")
    }

    private func testConnection() {
        connectionStatus = .testing

        // Simulate connection test
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            if apiKey.count > 10 {
                connectionStatus = .success
            } else {
                connectionStatus = .failed("Invalid API key format")
            }
        }
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()
        AIServiceSectionView(
            selectedProvider: .constant(.openai),
            apiKey: .constant("")
        )
        .padding()
    }
    .preferredColorScheme(.dark)
}
