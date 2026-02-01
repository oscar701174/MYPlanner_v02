//
//  RhythmGroupTextView.swift
//  MYPlanner_v02
//
//  ============================================================
//  UI: 리듬 그룹 기반 강세 표시 컴포넌트 (공통)
//  ============================================================
//
//  사용 위치:
//  - ScheduleDetailView (일정 상세 화면)
//  - MyExpressionsScreen (즐겨찾기 표현 목록)
//  - ResultScreen (연습 결과 화면)
//
//  주요 기능:
//  - 영어 문장을 리듬 그룹으로 분할하여 표시
//  - 기능어(function words)는 다음 내용어에 연결
//  - TTS 재생 시 글자 크기와 opacity로 하이라이팅
//
//  리듬 그룹 규칙:
//  - 기능어 (a, the, to, you 등): 작은 글씨, 낮은 opacity
//  - 내용어 (강세 단어): 큰 글씨, 높은 opacity
//  - 하이라이트 시: 크기 1.3배, 밝은 색상
//
//  예시:
//  "Could you pass the salt, please?"
//  → [couldyou] [PASS] [theSALT] [PLEASE]
//

import SwiftUI

// MARK: - Rhythm Group Accent Text View (공통 컴포넌트)

struct RhythmGroupAccentText: View {
    let originalText: String
    let highlightedWord: String?

    // 원본 문장에서 단어 추출
    private var originalWords: [String] {
        originalText
            .components(separatedBy: .whitespaces)
            .filter { !$0.isEmpty }
            .map { $0.trimmingCharacters(in: .punctuationCharacters) }
    }

    // 단어별 expected accent (AccentFormatter 로직 사용)
    private var wordAccents: [String] {
        originalWords.map { word in
            AccentFormatter.shared.formatWord(word)
        }
    }

    // 단어별 expected stress level
    private var expectedStressLevels: [StressLevel] {
        wordAccents.map { accent in
            getStressLevelFromAccent(accent)
        }
    }

    // 리듬 그룹 생성 (기능어 + 내용어 연결)
    private var rhythmGroups: [CommonRhythmGroup] {
        CommonRhythmGroupBuilder.buildGroups(
            words: originalWords,
            stressLevels: expectedStressLevels
        )
    }

    var body: some View {
        HStack(spacing: 6) {
            ForEach(rhythmGroups) { group in
                CommonRhythmGroupText(
                    group: group,
                    isHighlighted: group.isHighlighted(currentWord: highlightedWord)
                )
            }
        }
        .animation(.easeInOut(duration: 0.12), value: highlightedWord)
    }

    private func getStressLevelFromAccent(_ accent: String) -> StressLevel {
        let uppercaseCount = accent.filter { $0.isUppercase }.count
        let letterCount = accent.filter { $0.isLetter }.count

        if letterCount == 0 { return .none }

        // «markers» for secondary
        if accent.contains("«") || accent.contains("»") {
            return .secondary
        }

        let ratio = Double(uppercaseCount) / Double(letterCount)
        if ratio >= 0.5 {
            return .primary
        } else {
            return .none
        }
    }
}

// MARK: - Common Rhythm Group

/// 리듬 그룹 - 연속으로 발음되는 단어들의 묶음
struct CommonRhythmGroup: Identifiable {
    let id = UUID()
    let words: [CommonWordStressInfo]

    /// 그룹 내에서 가장 강한 강세 레벨
    var dominantStress: StressLevel {
        words.map(\.stressLevel).max(by: { $0.rawValue < $1.rawValue }) ?? .none
    }

    /// 그룹이 하이라이트되어야 하는지 (TTS 재생 중)
    func isHighlighted(currentWord: String?) -> Bool {
        guard let current = currentWord?.lowercased(), !current.isEmpty else { return false }
        return words.contains { word in
            word.text.lowercased() == current ||
            word.text.lowercased().contains(current) ||
            current.contains(word.text.lowercased())
        }
    }
}

struct CommonWordStressInfo {
    let text: String
    let stressLevel: StressLevel
}

// MARK: - Common Function Words

/// 기능어 목록 (약하게 발음되는 단어들)
enum CommonFunctionWords {
    static let list: Set<String> = [
        // Articles (관사)
        "a", "an", "the",
        // Pronouns (대명사)
        "i", "you", "he", "she", "it", "we", "they", "me", "him", "her", "us", "them",
        "my", "your", "his", "her", "its", "our", "their",
        // Prepositions (전치사)
        "to", "for", "of", "in", "on", "at", "by", "with", "from", "as",
        // Auxiliaries (조동사)
        "can", "could", "will", "would", "shall", "should", "may", "might", "must",
        "do", "does", "did", "have", "has", "had", "be", "am", "is", "are", "was", "were",
        // Conjunctions (접속사)
        "and", "or", "but", "so", "if", "that", "when", "while", "because",
        // Others
        "not", "just", "about"
    ]

    static func isFunctionWord(_ word: String) -> Bool {
        list.contains(word.lowercased().trimmingCharacters(in: .punctuationCharacters))
    }
}

// MARK: - Common Rhythm Group Builder

/// 리듬 그룹 생성기
enum CommonRhythmGroupBuilder {
    /// 단어 배열을 리듬 그룹으로 분할
    /// 규칙: 기능어들은 다음에 오는 내용어(강세 단어)에 붙음
    /// 예: "Could you pass the salt please" → [couldyou] [PASS] [theSALT] [PLEASE]
    static func buildGroups(words: [String], stressLevels: [StressLevel]) -> [CommonRhythmGroup] {
        var groups: [CommonRhythmGroup] = []
        var currentGroupWords: [CommonWordStressInfo] = []

        for (index, word) in words.enumerated() {
            let stressLevel = index < stressLevels.count ? stressLevels[index] : .none
            let isFunctionWord = CommonFunctionWords.isFunctionWord(word)
            let hasStress = stressLevel == .primary || stressLevel == .secondary

            let wordInfo = CommonWordStressInfo(
                text: word,
                stressLevel: stressLevel
            )

            if isFunctionWord && !hasStress {
                // 기능어: 현재 그룹에 추가 (다음 강세 단어에 붙음)
                currentGroupWords.append(wordInfo)
            } else {
                // 내용어/강세 단어: 현재 축적된 기능어들과 함께 그룹 생성
                currentGroupWords.append(wordInfo)
                groups.append(CommonRhythmGroup(words: currentGroupWords))
                currentGroupWords = []
            }
        }

        // 남은 기능어들이 있으면 마지막 그룹으로 추가
        if !currentGroupWords.isEmpty {
            groups.append(CommonRhythmGroup(words: currentGroupWords))
        }

        return groups
    }
}

// MARK: - Common Rhythm Group Text View (글자 크기 + Opacity 기반 하이라이팅)

struct CommonRhythmGroupText: View {
    let group: CommonRhythmGroup
    var isHighlighted: Bool = false

    // 하이라이트 시 크기 배율
    private let highlightScale: CGFloat = 1.25

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(group.words.enumerated()), id: \.offset) { _, wordInfo in
                Text(displayText(for: wordInfo))
                    .font(.system(size: fontSize(for: wordInfo), weight: fontWeight(for: wordInfo)))
                    .foregroundColor(textColor(for: wordInfo))
            }
        }
    }

    private func displayText(for info: CommonWordStressInfo) -> String {
        switch info.stressLevel {
        case .primary:
            return info.text.uppercased()
        case .secondary:
            return info.text.capitalized
        case .none:
            return info.text.lowercased()
        }
    }

    private func fontSize(for info: CommonWordStressInfo) -> CGFloat {
        let baseSize: CGFloat = switch info.stressLevel {
        case .primary: 15
        case .secondary: 13
        case .none: 11
        }
        return isHighlighted ? baseSize * highlightScale : baseSize
    }

    private func fontWeight(for info: CommonWordStressInfo) -> Font.Weight {
        if isHighlighted {
            switch info.stressLevel {
            case .primary: return .heavy
            case .secondary: return .bold
            case .none: return .medium
            }
        }
        switch info.stressLevel {
        case .primary: return .bold
        case .secondary: return .semibold
        case .none: return .light
        }
    }

    private func textColor(for info: CommonWordStressInfo) -> Color {
        if isHighlighted {
            // 하이라이트 시: 밝은 민트색, 높은 opacity
            return .accentMint
        }

        // 강세 레벨에 따른 색상 + opacity
        switch info.stressLevel {
        case .primary:
            return .accentCyan  // 밝은 시안
        case .secondary:
            return .accentCyan.opacity(0.65)  // 약간 흐린 시안
        case .none:
            return .textMuted.opacity(0.6)  // 흐린 회색
        }
    }
}

// MARK: - Preview

#Preview("Rhythm Group Accent Text") {
    VStack(spacing: 24) {
        // 예시 1: Could you pass the salt, please?
        VStack(alignment: .leading, spacing: 8) {
            Text("Normal:")
                .font(.caption)
                .foregroundColor(.textMuted)
            RhythmGroupAccentText(
                originalText: "Could you pass the salt, please?",
                highlightedWord: nil
            )
        }

        VStack(alignment: .leading, spacing: 8) {
            Text("Highlighted 'pass':")
                .font(.caption)
                .foregroundColor(.textMuted)
            RhythmGroupAccentText(
                originalText: "Could you pass the salt, please?",
                highlightedWord: "pass"
            )
        }

        VStack(alignment: .leading, spacing: 8) {
            Text("Highlighted 'salt':")
                .font(.caption)
                .foregroundColor(.textMuted)
            RhythmGroupAccentText(
                originalText: "Could you pass the salt, please?",
                highlightedWord: "salt"
            )
        }

        // 예시 2: Dinner is ready!
        VStack(alignment: .leading, spacing: 8) {
            Text("Example 2:")
                .font(.caption)
                .foregroundColor(.textMuted)
            RhythmGroupAccentText(
                originalText: "Dinner is ready!",
                highlightedWord: "dinner"
            )
        }
    }
    .padding()
    .background(Color.appBackground)
    .preferredColorScheme(.dark)
}
