//
//  PracticeScreen.swift
//  MYPlanner_v02
//
//  Practice screen for recording pronunciation
//

import SwiftUI

struct PracticeScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedTab: Tab
    @State private var audioService: AudioRecordingService?
    @State private var showResult = false
    @State private var showPermissionAlert = false
    @State private var practiceResult: PracticeResult?

    // Computed properties for safe access
    private var isRecording: Bool {
        audioService?.isRecording ?? false
    }

    private var audioSamples: [Float] {
        audioService?.audioSamples ?? Array(repeating: 0, count: 33)
    }

    private var permissionGranted: Bool {
        audioService?.permissionGranted ?? false
    }

    // Optional word to practice (if nil, uses default phrase)
    var word: Word?

    // Phrase data (uses word if provided, otherwise defaults)
    private var phrase: String {
        word?.expression ?? "Prepare for the meeting"
    }

    private var phonetic: String {
        word?.phonetic.isEmpty == false ? word!.phonetic : "pre-PARE for the MEET-ing"
    }

    private var recordingTimeString: String {
        let duration = audioService?.recordingDuration ?? 0
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        let tenths = Int((duration.truncatingRemainder(dividingBy: 1)) * 10)
        return String(format: "%d:%02d.%d", minutes, seconds, tenths)
    }

    var body: some View {
        ZStack {
            // Background
            Color.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Status Bar
                StatusBarView()
                    .accessibilityIdentifier(PracticeScreenIdentifiers.statusBar)

                // Navigation Bar
                HStack {
                    Button("Cancel") {
                        if isRecording {
                            audioService?.stopRecording()
                        }
                        dismiss()
                    }
                    .font(.appBody)
                    .foregroundColor(.accentCyan)
                    .accessibilityIdentifier(PracticeScreenIdentifiers.cancelButton)

                    Spacer()

                    Button {
                        if isRecording {
                            audioService?.stopRecording()
                        }
                        dismiss()
                    } label: {
                        Text("\u{2715}")
                            .font(.system(size: 20))
                            .foregroundColor(.textMuted)
                    }
                    .accessibilityIdentifier(PracticeScreenIdentifiers.closeButton)
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)

                Spacer()
                    .frame(height: 40)

                // Phrase Section
                VStack(spacing: 8) {
                    Text("Say this phrase:")
                        .font(.appCaption)
                        .fontWeight(.bold)
                        .foregroundColor(.textMuted)
                        .accessibilityIdentifier(PracticeScreenIdentifiers.instructionLabel)

                    Text(phrase)
                        .font(.appHeading)
                        .foregroundColor(.textSecondary)
                        .multilineTextAlignment(.center)
                        .accessibilityIdentifier(PracticeScreenIdentifiers.phraseLabel)

                    Text(phonetic)
                        .font(.appBody)
                        .foregroundColor(.textMuted)
                        .accessibilityIdentifier(PracticeScreenIdentifiers.phoneticLabel)
                }
                .padding(.horizontal, 24)

                Spacer()
                    .frame(height: 40)

                // Avatar
                Image("avatar")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 120, height: 140)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Avatar")
                    .accessibilityIdentifier(PracticeScreenIdentifiers.avatarImage)

                Spacer()
                    .frame(height: 40)

                // Soundwave Visualizer
                SoundwaveVisualizerView(
                    isRecording: isRecording,
                    audioSamples: audioSamples
                )
                .accessibilityIdentifier(PracticeScreenIdentifiers.soundwaveContainer)

                // Recording duration
                if isRecording {
                    Text(recordingTimeString)
                        .font(.appBodyMedium)
                        .foregroundColor(.accentCyan)
                        .padding(.top, 8)
                }

                Spacer()
                    .frame(height: isRecording ? 24 : 40)

                // Record Button
                Button {
                    // Toggle recording state
                } label: {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 12, height: 12)

                        Text(isRecording ? "Stop Recording" : "Record")
                            .font(.appCaption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    .frame(width: 180, height: 56)
                    .background(Color.errorRed)
                    .cornerRadius(28)
                }
                .buttonStyle(PlainButtonStyle())
                .simultaneousGesture(
                    LongPressGesture(minimumDuration: 0.1)
                        .onChanged { _ in
                            startRecording()
                        }
                )
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .onEnded { _ in
                            if isRecording {
                                stopRecordingAndShowResult()
                            }
                        }
                )
                .accessibilityElement(children: .ignore)
                .accessibilityAddTraits(.isButton)
                .accessibilityLabel("Record")
                .accessibilityIdentifier(PracticeScreenIdentifiers.recordButton)

                // Recording Label
                Text(isRecording ? "Release to stop" : "Hold to record")
                    .font(.appBody)
                    .foregroundColor(.textMuted)
                    .padding(.top, 16)
                    .accessibilityIdentifier(PracticeScreenIdentifiers.holdToRecordLabel)

                Spacer()

                // Tab Bar
                TabBarView(
                    selectedTab: $selectedTab,
                    accessibilityID: PracticeScreenIdentifiers.tabBar
                )
            }
        }
        .accessibilityIdentifier(PracticeScreenIdentifiers.screenContainer)
        .fullScreenCover(isPresented: $showResult) {
            ResultScreen(
                selectedTab: $selectedTab,
                word: word,
                practiceResult: practiceResult
            )
        }
        .alert("Microphone Access Required", isPresented: $showPermissionAlert) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Please enable microphone access in Settings to record your pronunciation.")
        }
        .onAppear {
            if audioService == nil {
                audioService = AudioRecordingService()
            }
            Task {
                await audioService?.checkPermission()
            }
        }
    }

    private func startRecording() {
        if !permissionGranted {
            showPermissionAlert = true
            return
        }
        audioService?.startRecording()
    }

    private func stopRecordingAndShowResult() {
        let recordingURL = audioService?.getRecordingURL()
        let duration = audioService?.getRecordingDuration() ?? 0
        audioService?.stopRecording()

        practiceResult = PracticeResult(
            recordingURL: recordingURL,
            expectedPhrase: phrase,
            recordingDuration: duration,
            word: word
        )
        showResult = true
    }
}

// MARK: - Soundwave Visualizer

struct SoundwaveVisualizerView: View {
    let isRecording: Bool
    var audioSamples: [Float]

    // Waveform colors (yellow to orange gradient)
    private let waveformColors: [Color] = [
        Color(hex: "FFCC33"),
        Color(hex: "FFB226"),
        Color(hex: "FF991A"),
        Color(hex: "FF800D"),
        Color(hex: "FF8C14"),
        Color(hex: "FF991A"),
        Color(hex: "FFA61A"),
        Color(hex: "FF800D"),
        Color(hex: "FF8C14"),
        Color(hex: "FFBF26"),
        Color(hex: "FF991A"),
        Color(hex: "FF800D"),
        Color(hex: "FF8C14"),
        Color(hex: "FF800D"),
        Color(hex: "FF7305"),
        Color(hex: "FF991A"),
        Color(hex: "FF800D"),
        Color(hex: "FF8C14"),
        Color(hex: "FFA61A"),
        Color(hex: "FF800D"),
        Color(hex: "FF7305"),
        Color(hex: "FF8C14"),
        Color(hex: "FF991A"),
        Color(hex: "FF800D"),
        Color(hex: "FF8C14"),
        Color(hex: "FF7305"),
        Color(hex: "FF800D"),
        Color(hex: "FFA61A"),
        Color(hex: "FF800D"),
        Color(hex: "FF991A"),
        Color(hex: "FFB226"),
        Color(hex: "FFBF33"),
        Color(hex: "FFCC40")
    ]

    // Static bar heights for non-recording state
    private let staticBarHeights: [CGFloat] = [
        20, 40, 70, 90, 60, 80, 50, 100, 70, 30,
        50, 80, 60, 90, 70, 40, 100, 70, 50, 80,
        90, 60, 50, 80, 60, 90, 70, 40, 80, 60,
        40, 30, 20
    ]

    private let maxHeight: CGFloat = 100
    private let minHeight: CGFloat = 8

    var body: some View {
        HStack(alignment: .center, spacing: 7) {
            ForEach(0..<33, id: \.self) { index in
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(waveformColors[index % waveformColors.count])
                    .frame(width: 3, height: barHeight(for: index))
                    .animation(.easeOut(duration: 0.1), value: audioSamples)
            }
        }
        .frame(height: maxHeight)
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background(Color.cardBackground)
        .cornerRadius(16)
        .padding(.horizontal, 24)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Soundwave visualizer")
    }

    private func barHeight(for index: Int) -> CGFloat {
        if isRecording && index < audioSamples.count {
            let sample = CGFloat(audioSamples[index])
            return minHeight + sample * (maxHeight - minHeight)
        } else {
            return minHeight
        }
    }
}

#Preview {
    PracticeScreen(selectedTab: .constant(.practice))
}
