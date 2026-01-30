//
//  AppColors.swift
//  MYPlanner_v02
//
//  Design System - Color Tokens
//

import SwiftUI

extension Color {
    // MARK: - Background Colors
    static let appBackground = Color(hex: "0D1B2A")
    static let cardBackground = Color(hex: "1B263B")
    static let surfaceBackground = Color(hex: "24324A")  // Elevated surface

    // MARK: - Accent Colors
    static let accentCyan = Color(hex: "00D4FF")
    static let accentMint = Color(hex: "00F5D4")
    static let accentYellow = Color(hex: "FFCC33")
    static let accentOrange = Color(hex: "FF9933")
    static let accentRed = Color(hex: "FF5A5A")
    static let accentRecording = Color(hex: "FF5A5A")  // Same as accentRed for recording state

    // MARK: - Semantic Colors
    static let errorRed = accentRed
    static let warningYellow = accentYellow

    // MARK: - Text Colors
    static let textPrimary = Color.white
    static let textSecondary = Color(hex: "E0E1DD")
    static let textMuted = Color(hex: "778DA9")

    // MARK: - Stroke Colors
    static let strokeDark = Color(hex: "24324A")
    static let strokeAccent = Color(hex: "0080CC")

    // MARK: - Waveform Colors
    static let waveformYellow = Color(hex: "FFCC33")
    static let waveformOrange = Color(hex: "FF800D")
    static let waveformDeepOrange = Color(hex: "FF7305")
}

// MARK: - Hex Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
