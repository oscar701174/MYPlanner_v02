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
    @State private var showSaveConfirmation = false

    private let keychainService = KeychainService()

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

                        // Save Confirmation
                        if showSaveConfirmation {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.accentMint)

                                Text("API key saved securely!")
                                    .font(.appSmall)
                                    .foregroundColor(.accentMint)

                                Spacer()
                            }
                            .padding(.horizontal, 4)
                            .transition(.opacity)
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
        .onAppear {
            loadAPIKey()
        }
        .onChange(of: selectedProvider) { _, _ in
            // Provider 변경 시 해당 Provider의 API 키 로드
            loadAPIKey()
            connectionStatus = .idle
        }
        .animation(.easeInOut(duration: 0.3), value: showSaveConfirmation)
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
        let success: Bool = keychainService.saveAPIKey(apiKey)
        if success {
            showSaveConfirmation = true
            connectionStatus = .idle

            // Hide confirmation after 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                showSaveConfirmation = false
            }
        } else {
            connectionStatus = .failed("Failed to save API key")
        }
    }

    private func testConnection() {
        connectionStatus = .testing

        // Test connection using AIService
        Task {
            do {
                let aiService = AIService()
                _ = try await aiService.generateExpression(for: "test")

                await MainActor.run {
                    connectionStatus = .success
                }
            } catch AIServiceError.noAPIKey {
                await MainActor.run {
                    connectionStatus = .failed("API key not saved. Please save first.")
                }
            } catch AIServiceError.apiError(let message) {
                await MainActor.run {
                    connectionStatus = .failed("API Error: \(message)")
                }
            } catch {
                await MainActor.run {
                    connectionStatus = .failed("Connection failed: \(error.localizedDescription)")
                }
            }
        }
    }

    private func loadAPIKey() {
        if let savedKey: String = keychainService.retrieveAPIKey() {
            apiKey = savedKey
        }
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()
        AIServiceSectionView(
            selectedProvider: .constant(.alan),
            apiKey: .constant("")
        )
        .padding()
    }
    .preferredColorScheme(.dark)
}
