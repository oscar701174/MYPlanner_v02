//
//  AIServiceProvider.swift
//  MYPlanner_v02
//
//  Enum defining available AI service providers for speech analysis
//

import Foundation

enum AIServiceProvider: String, CaseIterable, Identifiable {
    case openai = "OpenAI"
    case anthropic = "Anthropic"
    case google = "Google"
    case azure = "Azure"
    case local = "Local"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .openai: return "OpenAI"
        case .anthropic: return "Anthropic"
        case .google: return "Google Cloud"
        case .azure: return "Azure AI"
        case .local: return "Local (On-device)"
        }
    }

    var description: String {
        switch self {
        case .openai: return "GPT-4 and Whisper API"
        case .anthropic: return "Claude API"
        case .google: return "Gemini and Speech-to-Text"
        case .azure: return "Azure Cognitive Services"
        case .local: return "On-device processing (no API key required)"
        }
    }

    var requiresAPIKey: Bool {
        self != .local
    }

    var apiKeyPlaceholder: String {
        switch self {
        case .openai: return "sk-..."
        case .anthropic: return "sk-ant-..."
        case .google: return "AIza..."
        case .azure: return "Enter your Azure key"
        case .local: return ""
        }
    }
}
