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
    @State private var isButtonPressed = false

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

    // Optional expression to practice (from Schedule)
    var expression: Expression?

    // Phrase data (uses expression > word > default)
    private var phrase: String {
        if let expression = expression {
            return expression.english
        }
        return word?.expression ?? "Prepare for the meeting"
    }

    private var phonetic: String {
        if let expression = expression {
            return expression.formattedAccent
        }
        if let word = word, !word.phonetic.isEmpty {
            return word.phonetic
        }
        return "pre-PARE for the MEET-ing"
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
                // Navigation Bar (Status bar is provided by iOS for fullScreenCover)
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
                RecordButton(
                    isRecording: isRecording,
                    isPressed: isButtonPressed,
                    onPress: {
                        isButtonPressed = true
                    },
                    onRelease: {
                        isButtonPressed = false
                        if isRecording {
                            stopRecordingAndShowResult()
                        }
                    },
                    onLongPress: {
                        startRecording()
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

        // Capture audio samples BEFORE stopping (for stress analysis)
        let samples = audioService?.recordedSamples ?? []
        let sampleRate = audioService?.recordedSampleRate ?? 16000

        audioService?.stopRecording()

        print("🎤 PracticeScreen: Recording stopped")
        print("🎤 PracticeScreen: Recording URL: \(recordingURL?.lastPathComponent ?? "nil")")
        print("🎤 PracticeScreen: Duration: \(duration)s")
        print("🎤 PracticeScreen: Expected phrase: \(phrase)")
        print("🎤 PracticeScreen: Audio samples count: \(samples.count), sampleRate: \(sampleRate)")

        practiceResult = PracticeResult(
            recordingURL: recordingURL,
            expectedPhrase: phrase,
            recordingDuration: duration,
            word: word,
            expression: expression,
            recordedSamples: samples,
            sampleRate: sampleRate
        )

        // Clear samples from service after capturing
        audioService?.clearRecordedSamples()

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

// MARK: - Record Button with Press Animation

struct RecordButton: View {
    let isRecording: Bool
    let isPressed: Bool
    var onPress: () -> Void
    var onRelease: () -> Void
    var onLongPress: () -> Void

    @State private var pulseScale: CGFloat = 1.0

    var body: some View {
        ZStack {
            // Pulse ring animation when pressed/recording
            if isPressed || isRecording {
                Circle()
                    .stroke(Color.accentRecording.opacity(0.3), lineWidth: 3)
                    .frame(width: 200, height: 200)
                    .scaleEffect(pulseScale)
                    .opacity(2 - pulseScale)
                    .animation(
                        .easeOut(duration: 1.0).repeatForever(autoreverses: false),
                        value: pulseScale
                    )

                Circle()
                    .stroke(Color.accentRecording.opacity(0.2), lineWidth: 2)
                    .frame(width: 220, height: 220)
                    .scaleEffect(pulseScale * 0.9)
                    .opacity(2 - pulseScale)
                    .animation(
                        .easeOut(duration: 1.0).repeatForever(autoreverses: false).delay(0.2),
                        value: pulseScale
                    )
            }

            // Main button
            HStack(spacing: 8) {
                // Recording indicator dot with pulse
                ZStack {
                    if isRecording {
                        Circle()
                            .fill(Color.white.opacity(0.5))
                            .frame(width: 20, height: 20)
                            .scaleEffect(pulseScale > 1.3 ? 1.5 : 1.0)
                            .animation(
                                .easeInOut(duration: 0.5).repeatForever(autoreverses: true),
                                value: pulseScale
                            )
                    }

                    Circle()
                        .fill(Color.white)
                        .frame(width: 12, height: 12)
                }

                Text(isRecording ? "Stop Recording" : "Record")
                    .font(.appCaption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            .frame(width: 180, height: 56)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color.accentRecording)
                    .shadow(
                        color: isPressed || isRecording ? Color.accentRecording.opacity(0.6) : Color.clear,
                        radius: isPressed || isRecording ? 12 : 0,
                        x: 0,
                        y: 0
                    )
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: isPressed)
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressed {
                        onPress()
                        // Start long press timer
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            if isPressed && !isRecording {
                                onLongPress()
                            }
                        }
                    }
                }
                .onEnded { _ in
                    onRelease()
                }
        )
        .onAppear {
            pulseScale = 1.0
        }
        .onChange(of: isPressed) { _, newValue in
            if newValue || isRecording {
                withAnimation {
                    pulseScale = 1.5
                }
            } else {
                pulseScale = 1.0
            }
        }
        .onChange(of: isRecording) { _, newValue in
            if newValue {
                withAnimation {
                    pulseScale = 1.5
                }
            } else {
                pulseScale = 1.0
            }
        }
    }
}

#Preview {
    PracticeScreen(selectedTab: .constant(.myExpressions))
}
