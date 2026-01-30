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

    // Results (populated after analysis)
    var transcription: String?
    var pronunciationScore: PronunciationScore?
    var isAnalyzed: Bool { pronunciationScore != nil }
}
