//
//  VoiceSectionView.swift
//  MYPlanner_v02
//
//  Settings section for TTS voice configuration
//  Supports Premium/Enhanced voice download guidance
//

import SwiftUI
import AVFAudio

struct VoiceSectionView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var ttsService = TTSService()
    @State private var showingVoiceInstructions = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Voice Settings")
                .font(.appSubheading)
                .foregroundColor(.textPrimary)
                .accessibilityIdentifier(SettingsScreenIdentifiers.voiceTitle)

            VStack(spacing: 0) {
                // Current Voice
                HStack {
                    Image(systemName: "speaker.wave.2.fill")
                        .foregroundColor(.accentCyan)
                        .frame(width: 24)

                    Text("Current Voice")
                        .font(.appBody)
                        .foregroundColor(.textPrimary)

                    Spacer()

                    Text(ttsService.currentVoiceName)
                        .font(.appBody)
                        .foregroundColor(.textMuted)
                        .lineLimit(1)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .accessibilityIdentifier(SettingsScreenIdentifiers.currentVoiceLabel)

                Divider()
                    .background(Color.strokeDark)

                // Voice Quality
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(.accentCyan)
                        .frame(width: 24)

                    Text("Voice Quality")
                        .font(.appBody)
                        .foregroundColor(.textPrimary)

                    Spacer()

                    Text(voiceQualityLabel)
                        .font(.appBodyMedium)
                        .foregroundColor(voiceQualityColor)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .accessibilityIdentifier(SettingsScreenIdentifiers.voiceQualityLabel)

                Divider()
                    .background(Color.strokeDark)

                // Download Premium Voices
                Button(action: { showingVoiceInstructions = true }) {
                    HStack {
                        Image(systemName: "arrow.down.circle")
                            .foregroundColor(.accentCyan)
                            .frame(width: 24)

                        Text("Download Premium Voices")
                            .font(.appBody)
                            .foregroundColor(.textPrimary)

                        Spacer()

                        Image(systemName: "info.circle")
                            .font(.system(size: 14))
                            .foregroundColor(.textMuted)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                }
                .accessibilityIdentifier(SettingsScreenIdentifiers.downloadVoicesButton)

                Divider()
                    .background(Color.strokeDark)

                // Test Voice
                Button(action: testVoice) {
                    HStack {
                        Image(systemName: "play.circle")
                            .foregroundColor(.accentCyan)
                            .frame(width: 24)

                        Text("Test Voice")
                            .font(.appBody)
                            .foregroundColor(.textPrimary)

                        Spacer()

                        if ttsService.isSpeaking {
                            ProgressView()
                                .scaleEffect(0.8)
                                .tint(.accentCyan)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                }
                .accessibilityIdentifier(SettingsScreenIdentifiers.testVoiceButton)
            }
            .background(Color.cardBackground)
            .cornerRadius(12)

            // Footer text
            Text("For better voice quality, download Premium voices from iOS Settings. Premium voices sound more natural like Siri.")
                .font(.appSmall)
                .foregroundColor(.textMuted)
                .padding(.horizontal, 4)
        }
        .padding(16)
        .background(Color.strokeDark.opacity(0.3))
        .cornerRadius(16)
        .accessibilityIdentifier(SettingsScreenIdentifiers.voiceSection)
        .alert("Download Premium Voices", isPresented: $showingVoiceInstructions) {
            Button("Open Settings") {
                openVoiceSettings()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("To download premium voices:\n\n1. Open Settings app\n2. Accessibility\n3. Spoken Content\n4. Voices\n5. English\n6. Tap a voice to download")
        }
        .onAppear {
            // Refresh voice when view appears
            ttsService.refreshVoice()
        }
        .onChange(of: scenePhase) { _, newPhase in
            // Refresh voice when returning from Settings app
            if newPhase == .active {
                ttsService.refreshVoice()
            }
        }
    }

    // MARK: - Voice Quality

    private var voiceQualityLabel: String {
        switch ttsService.currentVoiceQuality {
        case .premium: return "Premium"
        case .enhanced: return "Enhanced"
        default: return "Default"
        }
    }

    private var voiceQualityColor: Color {
        switch voiceQualityLabel {
        case "Premium": return .accentMint
        case "Enhanced": return .accentCyan
        default: return .textMuted
        }
    }

    // MARK: - Actions

    private func testVoice() {
        if ttsService.isSpeaking {
            ttsService.stop()
        } else {
            ttsService.speak("Hello! This is a test of the current voice setting. How does it sound?")
        }
    }

    private func openVoiceSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()
        VoiceSectionView()
            .padding()
    }
    .preferredColorScheme(.dark)
}
