# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

---

## Reference Documents

### Original MYPlanner Project
- **Location:** `~/MYDev/MYPlanner`
- **Purpose:** Reference implementation for speech recognition, pronunciation evaluation, and stress analysis
- **Key Services to Migrate:**
  - `SpeechRecognizer.swift` — Audio capture via AVAudioEngine with sample buffering
  - `SpokenStressAnalyzer.swift` — Pitch/intensity-based stress classification
  - `PronunciationEvaluator.swift` — Word-level accuracy scoring
  - `TextComparator.swift` — LCS-based diff algorithm
  - `TTSService.swift` — Text-to-speech with voice selection
  - `CMUDictionaryService.swift` — Phoneme lookup for accent marking
  - `SyllableService.swift` — Syllable separation with stress mapping
  - `AccentFormatter.swift` — Generates accent notation (e.g., "pre-PARE")

### Obsidian Design Documents
- **Location:** `~/Obsidian Vault/MYPlanner/`
- **Key Files:**
  | File | Content |
  |------|---------|
  | `step9.md` | Claude API integration + Keychain security for API keys |
  | `step10.md` | TTS (Text-to-Speech) with voice control and word highlighting |
  | `step10+CMU.md` | CMU Dictionary-based accent marking system |
  | `step11.md` | Speech recognition + pronunciation evaluation architecture |
  | `step11+SpokenStressAnalyzer.md` | Prosody analysis (Pitch 60% + Intensity 40%) |
  | `step11+SwiftUI_Closure_Capture_Issue.md` | Sheet presentation bug fix pattern |

### v2.0 Project Documents
- **Location:** `~/Obsidian Vault/MYPlanner_v02/`
- **Key Files:**
  | File | Content |
  |------|---------|
  | `plan.md` | 6-phase upgrade plan with Figma design specs |
  | `progress.md` | Completed work and remaining tasks |
  | `design.md` | Figma design system specifications |

---

## Build Commands

```bash
# Build the project
xcodebuild -scheme MYPlanner_v02 -destination 'platform=iOS Simulator,name=iPhone 16' build

# Run unit tests
xcodebuild test -scheme MYPlanner_v02 -destination 'platform=iOS Simulator,name=iPhone 16'

# Run UI tests
xcodebuild test -scheme MYPlanner_v02UITests -destination 'platform=iOS Simulator,name=iPhone 16'

# Run a single test
xcodebuild test -scheme MYPlanner_v02 -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:MYPlanner_v02Tests/MYPlanner_v02Tests/testExample

# Clean build
xcodebuild clean -scheme MYPlanner_v02
```

Or in Xcode: `Cmd+B` (build), `Cmd+U` (test all), `Cmd+Shift+U` (test without building).

## Project Overview

**MYPlanner v2.0 — Soundwave Focus**: iOS app for English pronunciation practice with real-time audio visualization and stress pattern analysis.

## Architecture

**Pattern:** MVVM + Protocol-based Dependency Injection

**Tech Stack:**
- SwiftUI for UI
- SwiftData for persistence (replaces Core Data)
- AVFoundation for audio capture (planned)

**Data Flow:**
```
SwiftUI View (@Query, @Environment)
    ↓
ModelContext (SwiftData)
    ↓
@Model classes (Item, etc.)
```

## Planned Folder Structure

```
MYPlanner_v02/
├── Core/
│   ├── Models/       # SwiftData @Model classes
│   ├── Services/     # Audio recognition, stress analysis
│   └── Protocols/    # Protocol definitions for DI
├── Shared/
│   ├── Styles/       # AppColors, AppFonts, AppSizes
│   └── Components/   # Reusable UI components
└── Features/
    ├── Today/
    ├── Practice/     # Speech practice with waveform
    ├── Calendar/
    ├── MyWords/
    └── Settings/
```

## Key Protocols (From Original MYPlanner)

These protocols are defined in `~/MYDev/MYPlanner/MYPlanner/Core/Protocols/`:

```swift
// Speech Recognition (SpeechRecognizing.swift)
protocol SpeechRecognizing {
    var isRecognizing: Bool { get }
    var authorizationStatus: SFSpeechRecognizerAuthorizationStatus { get }
    var recordedSamples: [Float] { get }  // Audio samples for waveform/stress analysis
    var sampleRate: Double { get }
    var recognitionResults: AsyncStream<SpeechRecognitionResult> { get }

    func requestAuthorization() async -> Bool
    func startRecognition(locale: Locale) async throws
    func stopRecognition()
}

// Stress Analysis (SpokenStressAnalyzing.swift)
protocol SpokenStressAnalyzing {
    func analyzeStress(
        samples: [Float],
        sampleRate: Double,
        recognizedText: String
    ) -> SpokenStressResult
}

// Pronunciation Evaluation (PronunciationEvaluating.swift)
protocol PronunciationEvaluating {
    func evaluate(recognized: String, original: String) -> PronunciationScore
}

// Text Comparison (TextComparing.swift)
protocol TextComparing {
    func compare(source: String, target: String) -> TextComparisonResult
}

// Audio Session (AudioSessionManaging.swift)
protocol AudioSessionManaging {
    func configureForRecording() throws
    func configureForPlayback() throws
    func deactivate() throws
}
```

### Data Models (From Original MYPlanner)

```swift
// Speech Recognition Result
struct SpeechRecognitionResult {
    let text: String
    let isFinal: Bool
    let segments: [SpeechSegment]  // Word-level: text, confidence, timestamp, duration
    let confidence: Float
}

// Spoken Stress Result
struct SpokenStressResult {
    let syllables: [SyllableStressInfo]  // text, pitch, intensity, stressLevel
    let accentNotation: String           // e.g., "ihavaMEETing"
}

// Pronunciation Score
struct PronunciationScore {
    let overallAccuracy: Float
    let wordResults: [WordResult]  // status: correct/mispronounced/missing/extra
    var grade: PronunciationGrade  // excellent/good/fair/needsPractice
}

// Text Comparison Result
struct TextComparisonResult {
    let differences: [TextDifference]  // match/substitution/insertion/deletion
    let matchPercentage: Float
}
```

### Audio Processing Pipeline

```
User speaks → SpeechRecognizer
                   │
    ┌──────────────┼──────────────┐
    │              │              │
    ▼              ▼              ▼
recordedSamples  recognizedText  confidence
    │              │              │
    ▼              │              │
SpokenStressAnalyzer             │
    │              │              │
    ▼              ▼              ▼
SpokenStressResult  ────────► PronunciationEvaluator
(user's actual                    │
stress pattern)                   ▼
                           PronunciationScore
                           (accuracy + word results)
```

### Stress Classification Algorithm

From `SpokenStressAnalyzer.swift`:
- **Weighted Score:** Pitch (60%) + Intensity (40%)
- **Classification:**
  - Top 25% → `primary` (UPPERCASE in accent notation)
  - 25-60% → `secondary` («markers» in accent notation)
  - Bottom 40% → `none` (lowercase)
- **Guaranteed:** At least 1 primary stress per utterance

## Design System

**Theme:** Dark mode only (`.preferredColorScheme(.dark)`)

**Colors:**
- Background: `#0D1B2A` (primary), `#1B263B` (surface), `#24324A` (elevated)
- Accent: `#00D4FF` (cyan), `#00F5D4` (mint), `#FF5A5A` (recording)

**Spacing (8pt grid):** xxs=4, xs=8, sm=12, md=16, lg=24, xl=32, xxl=48

**Radius:** sm=8, md=12, lg=16, xl=24, full=9999

## Performance Requirements

- Waveform rendering: 60fps (use Canvas API)
- Memory during recording: < 100MB
- App launch: < 2 seconds

---

## Known Issues & Solutions

### 1. SwiftUI Closure Capture in Lists

**Problem:** Sheet presentation fails when using closures in `List` + `ForEach`

**Solution (from step11+SwiftUI_Closure_Capture_Issue.md):**
```swift
// ❌ Bad: Closure captures stale state
.sheet(isPresented: $showSheet) {
    SheetView(item: selectedItem)  // selectedItem may be nil
}

// ✅ Good: Use sheet(item:) for single state management
.sheet(item: $selectedItem) { item in
    SheetView(item: item)  // item is guaranteed non-nil
}
```

### 2. kAXScrollToVisibleAction Error in UI Tests

**Problem:** TabBar buttons trigger scroll-to-visible errors

**Solution:**
```swift
if element.isHittable {
    element.tap()
} else {
    element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
}
```

### 3. AccessibilityIdentifier Not Applied

**Problem:** External `.accessibilityIdentifier()` doesn't propagate to nested views

**Solution:** Pass identifier as parameter, apply inside component:
```swift
struct MyComponent: View {
    let accessibilityID: String

    var body: some View {
        Button { ... }
            .accessibilityIdentifier(accessibilityID)  // Apply internally
    }
}
```

### 4. Audio Buffer Timing

**Problem:** Samples cleared before stress analysis completes

**Solution (from step11+SpokenStressAnalyzer.md):**
- Copy samples before stopping recognition
- Analyze stress before cleanup
- Use `Task` detachment for async cleanup

---

## Accent Notation Format

| Symbol | Meaning | Example |
|--------|---------|---------|
| UPPERCASE | Primary stress | MEET |
| lowercase | Unstressed | the |
| «brackets» | Secondary stress | «a» |
| hyphen | Syllable separator | pre-PARE |

**Examples:**
- "Prepare for the meeting" → `pre-PARE for the MEET-ing`
- "I have a meeting" → `ihav«a»MEET-ing`

---

## Migration Status (v1 → v2) - VERIFIED 2025-01-30

### Services Migration: ✅ COMPLETE
- [x] `SpeechRecognizer.swift` — 257줄 동일
- [x] `SpokenStressAnalyzer.swift` — 496줄 동일 (Pitch 60% + Intensity 40%)
- [x] `PronunciationEvaluator.swift` — 145줄 동일
- [x] `TextComparator.swift` — 126줄 동일 (LCS algorithm)
- [x] `TTSService.swift` — 194줄 동일 (word highlighting)
- [x] `CMUDictionaryService.swift` — 200줄 동일
- [x] `SyllableService.swift` — 171줄 동일
- [x] `AccentFormatter.swift` — 향상됨 (축약형 처리 추가: I'll, don't 등)
- [x] `KeychainService.swift` — NEW (API 키 보안 저장)
- [x] `AIService.swift` — NEW (Claude API 연동)

### Protocols: ✅ COMPLETE (5개 모두 동일)
- [x] `SpeechRecognizing.swift`
- [x] `PronunciationEvaluating.swift`
- [x] `TextComparing.swift`
- [x] `AudioSessionManaging.swift`
- [x] `SpokenStressAnalyzing.swift`

### Models: ✅ COMPLETE
- [x] `SpeechRecognitionResult.swift` — 동일
- [x] `SpokenStressResult.swift` — 동일
- [x] `PronunciationScore.swift` — 동일
- [x] `TextComparisonResult.swift` — 동일
- [x] `Expression.swift` — 향상됨 (formattedAccent, schedule 관계 추가)
- [x] `PracticeRecord.swift` — 동일

### UI Integration: ✅ COMPLETE
- [x] TTS + 단어 하이라이팅 (MyExpressionsScreen, ScheduleDetailView)
- [x] AccentFormatter 연결 발화 표기 (spaces 없음)
- [x] SpokenStressAnalyzer 연동 (ResultScreen)
- [x] StressComparisonCard 실제 강세 비교 표시
- [x] AudioRecordingService.recordedSamples 노출

### Test Files: ✅ COMPLETE
- [x] CMUDictionaryServiceTests.swift
- [x] SyllableServiceTests.swift
- [x] AccentFormatterTests.swift
- [x] TextComparatorTests.swift
- [x] PronunciationEvaluatorTests.swift
- [x] SpokenStressAnalyzerTests.swift
- [x] TTSServiceTests.swift
- [x] KeychainServiceTests.swift
- [x] AIServiceTests.swift

---

## Audio Processing Pipeline (IMPLEMENTED)

```
User speaks → AudioRecordingService
                     │
      ┌──────────────┼──────────────┐
      │              │              │
      ▼              ▼              ▼
recordedSamples   audioFile     sampleRate
      │              │              │
      │              ▼              │
      │       SpeechRecognitionService
      │              │              │
      ▼              ▼              ▼
SpokenStressAnalyzer transcription  confidence
      │              │              │
      ▼              ▼              ▼
SpokenStressResult ─────────► ResultScreen
(accentNotation)           (StressComparisonCard)
```

### Key Integration Points
1. **PracticeScreen**: 녹음 시작/중지, recordedSamples 캡처
2. **PracticeResult**: recordedSamples, sampleRate 전달
3. **ResultScreen**: SpokenStressAnalyzer.analyzeStress() 호출
4. **StressComparisonCard**: Expected vs Spoken 강세 패턴 비교 표시
