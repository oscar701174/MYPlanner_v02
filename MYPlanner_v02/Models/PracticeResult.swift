//
//  PracticeResult.swift
//  MYPlanner_v02
//
//  ============================================================
//  Model: 화면 간 연습 결과 전달용 데이터 구조
//  ============================================================
//
//  사용 위치:
//  - PracticeScreen → ResultScreen 데이터 전달
//  - ResultScreen → PracticeScreen (Try Again) 데이터 전달
//
//  주요 필드:
//  - recordingURL: 녹음 파일 경로
//  - expectedPhrase: 연습할 문장
//  - word/expression: 연습 대상 (Word 또는 Expression)
//  - recordedSamples: 오디오 샘플 (강세 분석용)
//
//  데이터 흐름:
//  ScheduleDetailView/MyExpressionsScreen
//      ↓ (selectedExpression)
//  PracticeScreen
//      ↓ (PracticeResult with expression)
//  ResultScreen
//      ↓ (PracticeResult.expression)
//  PracticeScreen (Try Again)
//
//  2025-01-30 수정사항:
//  - expression 필드 추가: Try Again 시 데이터 유지를 위해 필요
//    fullScreenCover(item:) 패턴 도입 후에도 데이터 흐름 보장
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
