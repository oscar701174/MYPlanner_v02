//
//  AIService.swift
//  MYPlanner_v02
//
//  ============================================================
//  Service: AI API 연동
//  ============================================================
//
//  사용 위치:
//  - ScheduleDetailView: 표현 생성 요청
//  - AIServiceSectionView: 연결 테스트
//
//  지원 Provider:
//  - OpenAI: GPT-4 API (POST, Bearer token)
//  - Alan: KDT API (GET, query parameter)
//  - Azure: Azure OpenAI (POST, api-key header)
//
//  Provider별 baseURL은 AIServiceProvider.baseURL에서 가져옴
//  선택된 Provider는 @AppStorage("selectedAIProvider")에 저장됨
//

import Foundation

// MARK: - Protocol for Dependency Injection

protocol URLSessionProtocol {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: URLSessionProtocol {}

// MARK: - Error Types

enum AIServiceError: Error, LocalizedError {
    case noAPIKey
    case invalidResponse
    case apiError(String)
    case unsupportedProvider

    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "API key not configured"
        case .invalidResponse:
            return "Invalid response from server"
        case .apiError(let message):
            return message
        case .unsupportedProvider:
            return "Unsupported AI provider"
        }
    }
}

// MARK: - AIService

struct AIService {

    // MARK: - Properties

    private let session: URLSessionProtocol
    private let keychain: KeychainService
    private let model: String = "gpt-4"

    /// 현재 선택된 Provider (Settings에서 설정)
    private var currentProvider: AIServiceProvider {
        let rawValue = UserDefaults.standard.string(forKey: "selectedAIProvider") ?? AIServiceProvider.alan.rawValue
        return AIServiceProvider(rawValue: rawValue) ?? .alan
    }

    /// Provider에 따른 baseURL
    private var baseURL: String {
        currentProvider.baseURL
    }

    // MARK: - Initialization

    init(
        session: URLSessionProtocol = URLSession.shared,
        keychain: KeychainService = KeychainService()
    ) {
        self.session = session
        self.keychain = keychain
    }

    // MARK: - Public Methods

    /// Generate English expressions for a given schedule/context
    /// - Parameter schedule: The schedule title or context in Korean
    /// - Returns: Generated English expressions as a single string
    func generateExpression(for schedule: String) async throws -> String {
        guard let apiKey: String = keychain.retrieveAPIKey()?.trimmingCharacters(in: .whitespacesAndNewlines),
              !apiKey.isEmpty else {
            print("[AIService] No API key found")
            throw AIServiceError.noAPIKey
        }

        print("[AIService] Generating expression for: \(schedule)")

        let request: URLRequest = try buildRequest(for: schedule, apiKey: apiKey)
        let (data, response): (Data, URLResponse) = try await session.data(for: request)

        // Debug: Print raw response
        if let jsonString: String = String(data: data, encoding: .utf8) {
            print("[AIService] Raw Response: \(jsonString)")
        }

        if let httpResponse: HTTPURLResponse = response as? HTTPURLResponse {
            print("[AIService] HTTP Status: \(httpResponse.statusCode)")
            if !(200...299).contains(httpResponse.statusCode) {
                throw AIServiceError.apiError("HTTP \(httpResponse.statusCode)")
            }
        }

        // Try to parse response - handle different formats
        let text: String

        // Debug: Print all keys in JSON
        if let jsonObject: [String: Any] = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            print("[AIService] JSON keys: \(jsonObject.keys)")
        }

        // First try: OpenAI format (choices[0].message.content)
        if let openAIResponse = try? JSONDecoder().decode(OpenAIResponse.self, from: data),
           let content = openAIResponse.choices.first?.message.content {
            text = content
        }
        // Second try: Claude format with content array
        else if let claudeResponse: ClaudeResponse = try? JSONDecoder().decode(ClaudeResponse.self, from: data),
           let content: String = claudeResponse.content.first?.text {
            text = content
        }
        // Third try: Simple response with common field names
        else if let jsonObject: [String: Any] = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            if let content: String = jsonObject["content"] as? String {
                text = content
            } else if let answer: String = jsonObject["answer"] as? String {
                text = answer
            } else if let response: String = jsonObject["response"] as? String {
                text = response
            } else if let message: String = jsonObject["message"] as? String {
                text = message
            } else if let result: String = jsonObject["result"] as? String {
                text = result
            } else if let dataStr: String = jsonObject["data"] as? String {
                text = dataStr
            } else if let output: String = jsonObject["output"] as? String {
                text = output
            } else {
                print("[AIService] Unknown JSON format: \(jsonObject)")
                throw AIServiceError.invalidResponse
            }
        }
        // Fourth try: Plain text response
        else if let plainText: String = String(data: data, encoding: .utf8), !plainText.isEmpty {
            text = plainText
        }
        else {
            print("[AIService] Could not parse response")
            throw AIServiceError.invalidResponse
        }

        print("[AIService] Generated: \(text)")
        return text
    }

    /// Generate multiple expressions for a schedule
    /// - Parameter schedule: The schedule title or context
    /// - Parameter count: Number of expressions to generate (default: 3)
    /// - Returns: Array of generated English expressions
    func generateExpressions(for schedule: String, count: Int = 3) async throws -> [String] {
        let response: String = try await generateExpression(for: schedule)

        // Parse response into individual expressions
        // Assumes response is separated by newlines or numbered list
        let expressions: [String] = response
            .components(separatedBy: CharacterSet.newlines)
            .map { line -> String in
                // Remove numbering like "1.", "1)", "- ", etc.
                var cleaned: String = line.trimmingCharacters(in: .whitespaces)

                // Remove number prefix patterns
                let patterns: [String] = ["^\\d+\\.\\s*", "^\\d+\\)\\s*", "^-\\s*", "^•\\s*"]
                for pattern in patterns {
                    if let regex: NSRegularExpression = try? NSRegularExpression(pattern: pattern) {
                        let range: NSRange = NSRange(cleaned.startIndex..., in: cleaned)
                        cleaned = regex.stringByReplacingMatches(
                            in: cleaned,
                            range: range,
                            withTemplate: ""
                        )
                    }
                }

                return cleaned.trimmingCharacters(in: .whitespaces)
            }
            .filter { !$0.isEmpty }

        // Return requested count or all if fewer available
        return Array(expressions.prefix(count))
    }

    // MARK: - Private Methods

    private func buildRequest(for schedule: String, apiKey: String) throws -> URLRequest {
        let prompt: String = "category:\(schedule), 할일: \(schedule), 이런 상황에서 유용한 영어표현 5개. 영어문장만"

        print("[AIService] Using provider: \(currentProvider.displayName)")
        print("[AIService] Base URL: \(baseURL)")

        switch currentProvider {
        case .openai:
            return try buildOpenAIRequest(prompt: prompt, apiKey: apiKey)

        case .alan:
            return try buildAlanRequest(prompt: prompt, apiKey: apiKey)

        case .azure:
            return try buildAzureRequest(prompt: prompt, apiKey: apiKey)
        }
    }

    /// OpenAI API 요청 (POST, Bearer token)
    private func buildOpenAIRequest(prompt: String, apiKey: String) throws -> URLRequest {
        guard let url = URL(string: baseURL) else {
            throw AIServiceError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let body: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "user", "content": prompt]
            ],
            "max_tokens": 1000
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        print("[AIService] OpenAI Request URL: \(url.absoluteString)")

        return request
    }

    /// Alan (KDT) API 요청 (GET, query parameter)
    private func buildAlanRequest(prompt: String, apiKey: String) throws -> URLRequest {
        var components = URLComponents(string: baseURL)
        components?.queryItems = [
            URLQueryItem(name: "content", value: prompt),
            URLQueryItem(name: "client_id", value: apiKey)
        ]

        guard let url = components?.url else {
            throw AIServiceError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        print("[AIService] Alan Request URL: \(url.absoluteString)")

        return request
    }

    /// Azure OpenAI API 요청 (POST, api-key header)
    private func buildAzureRequest(prompt: String, apiKey: String) throws -> URLRequest {
        guard let url = URL(string: baseURL) else {
            throw AIServiceError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "api-key")

        let body: [String: Any] = [
            "messages": [
                ["role": "user", "content": prompt]
            ],
            "max_tokens": 1000
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        print("[AIService] Azure Request URL: \(url.absoluteString)")

        return request
    }
}

// MARK: - Request/Response Models

private struct ClaudeRequest: Encodable {
    let model: String
    let maxTokens: Int
    let messages: [Message]

    struct Message: Encodable {
        let role: String
        let content: String
    }

    enum CodingKeys: String, CodingKey {
        case model
        case maxTokens = "max_tokens"
        case messages
    }
}

private struct ClaudeResponse: Decodable {
    let content: [Content]

    struct Content: Decodable {
        let type: String
        let text: String
    }
}

/// OpenAI API 응답 형식
private struct OpenAIResponse: Decodable {
    let choices: [Choice]

    struct Choice: Decodable {
        let message: Message
    }

    struct Message: Decodable {
        let content: String
    }
}
