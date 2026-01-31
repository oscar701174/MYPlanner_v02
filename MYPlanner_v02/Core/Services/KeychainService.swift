//
//  KeychainService.swift
//  MYPlanner_v02
//
//  Secure storage for API keys using iOS Keychain
//

import Foundation
import Security

struct KeychainService {
    private let service: String

    init(service: String = Bundle.main.bundleIdentifier ?? "com.myplanner.app") {
        self.service = service
    }

    // MARK: - Private Set Method

    private func set(_ value: Data, forKey key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecValueData as String: value,
        ]

        SecItemDelete(query as CFDictionary)
        let status: OSStatus = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }

    // MARK: - Public Set Method

    @discardableResult
    func set<T: CustomStringConvertible>(_ value: T, forKey key: String) -> Bool {
        guard let data: Data = value.description.data(using: .utf8) else {
            return false
        }
        return set(data, forKey: key)
    }

    // MARK: - Private Get Method

    private func getObject(forKey key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecMatchLimit as String: kSecMatchLimitOne,
            kSecReturnAttributes as String: true,
            kSecReturnData as String: true,
        ]

        var item: CFTypeRef?
        let status: OSStatus = SecItemCopyMatching(query as CFDictionary, &item)

        guard status == errSecSuccess else { return nil }
        guard let found: [String: Any] = item as? [String: Any] else { return nil }
        guard let data: Data = found[kSecValueData as String] as? Data else { return nil }

        return data
    }

    // MARK: - Public Get Methods

    func getString(forKey key: String) -> String? {
        guard let data: Data = getObject(forKey: key) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    func get(forKey key: String) -> Any? {
        guard let data: Data = getObject(forKey: key) else { return nil }
        guard let str: String = String(data: data, encoding: .utf8) else { return nil }

        // Type conversion
        let lowercased: String = str.lowercased()
        if lowercased == "true" { return true }
        if lowercased == "false" { return false }
        if let intValue: Int = Int(str) { return intValue }
        if let doubleValue: Double = Double(str) { return doubleValue }

        return str
    }

    // MARK: - Delete Method

    @discardableResult
    func delete(forKey key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
        ]

        let status: OSStatus = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
}

// MARK: - API Key Convenience Methods

extension KeychainService {

    private static let apiKeyIdentifier: String = "claude_api_key"

    /// 현재 선택된 Provider의 API 키 저장
    @discardableResult
    func saveAPIKey(_ apiKey: String) -> Bool {
        let trimmedKey: String = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        let provider = currentProvider
        return set(trimmedKey, forKey: apiKeyIdentifier(for: provider))
    }

    /// 현재 선택된 Provider의 API 키 조회
    func retrieveAPIKey() -> String? {
        let provider = currentProvider
        guard let key: String = getString(forKey: apiKeyIdentifier(for: provider)) else { return nil }
        return key.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 현재 선택된 Provider의 API 키 삭제
    @discardableResult
    func deleteAPIKey() -> Bool {
        let provider = currentProvider
        return delete(forKey: apiKeyIdentifier(for: provider))
    }

    var hasAPIKey: Bool {
        retrieveAPIKey() != nil
    }

    // MARK: - Provider-specific API Key Methods

    /// 특정 Provider의 API 키 저장
    @discardableResult
    func saveAPIKey(_ apiKey: String, for provider: AIServiceProvider) -> Bool {
        let trimmedKey: String = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        return set(trimmedKey, forKey: apiKeyIdentifier(for: provider))
    }

    /// 특정 Provider의 API 키 조회
    func retrieveAPIKey(for provider: AIServiceProvider) -> String? {
        guard let key: String = getString(forKey: apiKeyIdentifier(for: provider)) else { return nil }
        return key.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 특정 Provider의 API 키 삭제
    @discardableResult
    func deleteAPIKey(for provider: AIServiceProvider) -> Bool {
        delete(forKey: apiKeyIdentifier(for: provider))
    }

    // MARK: - Private Helpers

    /// 현재 선택된 Provider
    private var currentProvider: AIServiceProvider {
        let rawValue = UserDefaults.standard.string(forKey: "selectedAIProvider") ?? AIServiceProvider.alan.rawValue
        return AIServiceProvider(rawValue: rawValue) ?? .alan
    }

    /// Provider별 Keychain 키 생성
    private func apiKeyIdentifier(for provider: AIServiceProvider) -> String {
        "api_key_\(provider.rawValue.lowercased())"
    }
}
