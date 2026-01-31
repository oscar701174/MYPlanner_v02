//
//  AudioRecordingService.swift
//  MYPlanner_v02
//
//  Real-time audio recording with waveform data
//

import Foundation
import AVFoundation

@MainActor
@Observable
class AudioRecordingService {
    // MARK: - Observable Properties
    var isRecording = false
    var audioSamples: [Float] = Array(repeating: 0, count: 33)
    var permissionGranted = false
    var recordingDuration: TimeInterval = 0

    // MARK: - Audio Samples for Stress Analysis
    /// Raw audio samples collected during recording for SpokenStressAnalyzer
    private(set) var recordedSamples: [Float] = []
    /// Sample rate of the recorded audio (typically 44100 or 48000 Hz)
    private(set) var recordedSampleRate: Int = 16000

    // MARK: - Private Properties
    private var audioEngine: AVAudioEngine?
    private var inputNode: AVAudioInputNode?
    private var recordingStartTime: Date?
    private var durationTimer: Timer?

    // Audio file for saving
    private var audioFile: AVAudioFile?
    private var recordingURL: URL?

    // Sample buffer for averaging
    private var sampleBuffer: [Float] = []
    private let samplesPerBar = 1024

    // MARK: - Initialization

    init() {
        Task {
            await checkPermission()
        }
    }

    // MARK: - Permission

    func checkPermission() async {
        if #available(iOS 17.0, *) {
            let status = AVAudioApplication.shared.recordPermission
            permissionGranted = status == .granted

            if status == .undetermined {
                permissionGranted = await AVAudioApplication.requestRecordPermission()
            }
        } else {
            let status = AVAudioSession.sharedInstance().recordPermission
            permissionGranted = status == .granted

            if status == .undetermined {
                permissionGranted = await withCheckedContinuation { continuation in
                    AVAudioSession.sharedInstance().requestRecordPermission { granted in
                        continuation.resume(returning: granted)
                    }
                }
            }
        }
    }

    // MARK: - Recording Control

    func startRecording() {
        print("🎙️ AudioRecordingService: startRecording() called")
        guard permissionGranted else {
            print("🎙️ AudioRecordingService: Microphone permission not granted")
            return
        }

        do {
            print("🎙️ AudioRecordingService: Setting up audio session...")
            try setupAudioSession()
            print("🎙️ AudioRecordingService: Setting up audio engine...")
            try setupAudioEngine()
            print("🎙️ AudioRecordingService: Starting audio engine...")
            try startAudioEngine()

            isRecording = true
            recordingStartTime = Date()
            startDurationTimer()
            print("🎙️ AudioRecordingService: Recording started successfully, isRecording = \(isRecording)")

        } catch {
            print("🎙️ AudioRecordingService: Failed to start recording: \(error)")
            stopRecording()
        }
    }

    func stopRecording() {
        audioEngine?.stop()
        inputNode?.removeTap(onBus: 0)
        audioEngine = nil
        inputNode = nil

        // Close audio file
        audioFile = nil

        stopDurationTimer()
        isRecording = false

        // Verify recording file
        if let url = recordingURL {
            if FileManager.default.fileExists(atPath: url.path) {
                if let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
                   let size = attrs[.size] as? Int64 {
                    print("✅ AudioRecordingService: Recording saved to \(url.lastPathComponent), size: \(size) bytes")
                }
            } else {
                print("❌ AudioRecordingService: Recording file not found at \(url.path)")
            }
        }

        // Reset samples with animation-friendly decay
        resetSamples()

        // Deactivate audio session
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    // MARK: - Audio Setup

    private func setupAudioSession() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetooth])
        try session.setActive(true)
    }

    private func setupAudioEngine() throws {
        audioEngine = AVAudioEngine()
        guard let audioEngine = audioEngine else { return }

        inputNode = audioEngine.inputNode
        guard let inputNode = inputNode else { return }

        let format = inputNode.outputFormat(forBus: 0)

        // Store sample rate for stress analysis
        recordedSampleRate = Int(format.sampleRate)

        // Clear previous recording samples
        recordedSamples.removeAll()

        // Create recording file
        recordingURL = createRecordingURL()
        if let url = recordingURL {
            audioFile = try AVAudioFile(forWriting: url, settings: format.settings)
        }

        // Install tap for real-time audio processing
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            Task { @MainActor in
                self?.processAudioBuffer(buffer)
            }

            // Write to file
            if let audioFile = self?.audioFile {
                try? audioFile.write(from: buffer)
            }
        }
    }

    private func startAudioEngine() throws {
        guard let audioEngine = audioEngine else { return }
        try audioEngine.start()
    }

    // MARK: - Audio Processing

    private func processAudioBuffer(_ buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData?[0] else { return }
        let frameCount = Int(buffer.frameLength)

        // Calculate RMS for each frame
        var samples: [Float] = []
        for i in 0..<frameCount {
            samples.append(channelData[i])
        }

        // Store raw samples for stress analysis (keep signed values for pitch detection)
        recordedSamples.append(contentsOf: samples)

        // Use absolute values for visualization
        let absSamples: [Float] = samples.map { abs($0) }
        sampleBuffer.append(contentsOf: absSamples)

        // Update visualization when we have enough samples
        while sampleBuffer.count >= samplesPerBar {
            let chunk = Array(sampleBuffer.prefix(samplesPerBar))
            sampleBuffer.removeFirst(samplesPerBar)

            // Calculate RMS of chunk
            let rms = sqrt(chunk.reduce(0) { $0 + $1 * $1 } / Float(chunk.count))

            // Normalize and scale for visualization (0-1 range)
            let normalizedValue = min(1.0, rms * 10)

            // Shift samples left and add new value
            audioSamples.removeFirst()
            audioSamples.append(normalizedValue)
        }
    }

    // MARK: - Duration Timer

    private func startDurationTimer() {
        durationTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self = self, let startTime = self.recordingStartTime else { return }
                self.recordingDuration = Date().timeIntervalSince(startTime)
            }
        }
    }

    private func stopDurationTimer() {
        durationTimer?.invalidate()
        durationTimer = nil
    }

    // MARK: - Helpers

    private func createRecordingURL() -> URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let timestamp = Int(Date().timeIntervalSince1970)
        return documentsPath.appendingPathComponent("recording_\(timestamp).m4a")
    }

    private func resetSamples() {
        // Gradually reset samples for smooth animation
        audioSamples = Array(repeating: 0, count: 33)
        sampleBuffer.removeAll()
        // Note: recordedSamples is NOT cleared here - it's needed for stress analysis after recording stops
    }

    /// Clear recorded samples after stress analysis is complete
    func clearRecordedSamples() {
        recordedSamples.removeAll()
    }

    func getRecordingURL() -> URL? {
        return recordingURL
    }

    func getRecordingDuration() -> TimeInterval {
        return recordingDuration
    }
}
