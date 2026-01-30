//
//  PracticeResult.swift
//  MYPlanner_v02
//
//  Model for passing practice results between screens
//

import Foundation

struct PracticeResult {
    let recordingURL: URL?
    let expectedPhrase: String
    let recordingDuration: TimeInterval
    let word: Word?
    let expression: Expression?

    // Audio samples for stress analysis
    let recordedSamples: [Float]
    let sampleRate: Int

    // Results (populated after analysis)
    var transcription: String?
    var pronunciationScore: LocalPronunciationScore?
    var isAnalyzed: Bool { pronunciationScore != nil }

    init(
        recordingURL: URL?,
        expectedPhrase: String,
        recordingDuration: TimeInterval,
        word: Word?,
        expression: Expression? = nil,
        recordedSamples: [Float] = [],
        sampleRate: Int = 16000
    ) {
        self.recordingURL = recordingURL
        self.expectedPhrase = expectedPhrase
        self.recordingDuration = recordingDuration
        self.word = word
        self.expression = expression
        self.recordedSamples = recordedSamples
        self.sampleRate = sampleRate
    }
}
