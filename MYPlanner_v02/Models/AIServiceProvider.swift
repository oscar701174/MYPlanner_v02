//
//  AIServiceProvider.swift
//  MYPlanner_v02
//
//  ============================================================
//  Model: AI 서비스 제공자 정의
//  ============================================================
//
//  사용 위치:
//  - SettingsScreen: Provider 선택
//  - AIServiceSectionView: Provider 목록 표시
//  - AIService: baseURL 결정
//
//  지원 Provider:
//  - OpenAI: GPT-4 API
//  - Alan: KDT API (Azure Functions)
//  - Azure: Azure OpenAI Service
//

import Foundation

enum AIServiceProvider: String, CaseIterable, Identifiable {
    case openai = "OpenAI"
    case alan = "Alan"
    case azure = "Azure"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .openai: return "OpenAI"
        case .alan: return "Alan"
        case .azure: return "Azure"
        }
    }

    var description: String {
        switch self {
        case .openai: return "GPT-4 and Whisper API"
        case .alan: return "KDT API Service"
        case .azure: return "Azure OpenAI Service"
        }
    }

    var requiresAPIKey: Bool {
        true
    }

    var apiKeyPlaceholder: String {
        switch self {
        case .openai: return "sk-..."
        case .alan: return "Enter your client ID"
        case .azure: return "Enter your Azure key"
        }
    }

    /// API baseURL for each provider
    var baseURL: String {
        switch self {
        case .openai:
            return "https://api.openai.com/v1/chat/completions"
        case .alan:
            return "https://kdt-api-function.azurewebsites.net/api/v1/question"
        case .azure:
            return "https://your-resource.openai.azure.com/openai/deployments/your-deployment/chat/completions?api-version=2024-02-15-preview"
        }
    }
}
