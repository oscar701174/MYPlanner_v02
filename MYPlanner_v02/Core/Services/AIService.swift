//
//  AIService.swift
//  MYPlanner_v02
//
//  Claude API Integration for generating English expressions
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

    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "API key not configured"
        case .invalidResponse:
            return "Invalid response from server"
        case .apiError(let message):
            return message
        }
    }
}

// MARK: - AIService

struct AIService {

    // MARK: - Properties

    private let session: URLSessionProtocol
    private let keychain: KeychainService
    private let baseURL: String = "https://kdt-api-function.azurewebsites.net/api/v1/question"
    private let model: String = "claude-sonnet-4-20250514"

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

        // First try: Claude format with content array
        if let claudeResponse: ClaudeResponse = try? JSONDecoder().decode(ClaudeResponse.self, from: data),
           let content: String = claudeResponse.content.first?.text {
            text = content
        }
        // Second try: Simple response with common field names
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
        // Third try: Plain text response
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
        // Build content query matching API format
        let content: String = "category:\(schedule), 할일: \(schedule), 이런 상황에서 유용한 영어표현 5개. 영어문장만"

        // Build URL with query parameters
        var components: URLComponents? = URLComponents(string: baseURL)
        components?.queryItems = [
            URLQueryItem(name: "content", value: content),
            URLQueryItem(name: "client_id", value: apiKey)
        ]

        guard let url: URL = components?.url else {
            throw AIServiceError.invalidResponse
        }

        print("[AIService] Request URL: \(url.absoluteString)")

        var request: URLRequest = URLRequest(url: url)
        request.httpMethod = "GET"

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
