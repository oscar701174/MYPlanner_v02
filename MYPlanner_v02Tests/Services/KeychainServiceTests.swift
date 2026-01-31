//
//  KeychainServiceTests.swift
//  MYPlanner_v02Tests
//
//  KeychainService unit tests
//

import XCTest
@testable import MYPlanner_v02

final class KeychainServiceTests: XCTestCase {

    var sut: KeychainService!

    override func setUp() {
        super.setUp()
        // Set default provider for tests
        UserDefaults.standard.set("Alan", forKey: "selectedAIProvider")
        sut = KeychainService(service: "com.myplanner.test")
    }

    override func tearDown() {
        sut.delete(forKey: "test_key")
        sut.deleteAPIKey()
        // Clean up all provider keys
        sut.deleteAPIKey(for: .openai)
        sut.deleteAPIKey(for: .alan)
        sut.deleteAPIKey(for: .azure)
        UserDefaults.standard.removeObject(forKey: "selectedAIProvider")
        sut = nil
        super.tearDown()
    }

    // MARK: - Set Tests

    func test_set_withValidKeyAndValue_returnTrue() {
        // Arrange
        let key: String = "test_key"
        let value: String = "test_value"

        // Act
        let result: Bool = sut.set(value, forKey: key)

        // Assert
        XCTAssertTrue(result)
    }

    // MARK: - GetString Tests

    func test_getString_afterSet_returnsCorrectValue() {
        // Arrange
        let key: String = "test_key"
        let value: String = "secret_value"
        sut.set(value, forKey: key)

        // Act
        let retrieved: String? = sut.getString(forKey: key)

        // Assert
        XCTAssertEqual(retrieved, value)
    }

    func test_getString_withNonExistentKey_returnsNil() {
        // Arrange
        let nonExistentKey: String = "non_existent"

        // Act
        let result: String? = sut.getString(forKey: nonExistentKey)

        // Assert
        XCTAssertNil(result)
    }

    // MARK: - Get Tests (Type Conversion)

    func test_get_withBoolTrue_returnsBool() {
        // Arrange
        sut.set(true, forKey: "test_key")

        // Act
        let result: Bool? = sut.get(forKey: "test_key") as? Bool

        // Assert
        XCTAssertEqual(result, true)
    }

    func test_get_withBoolFalse_returnsBool() {
        // Arrange
        sut.set(false, forKey: "test_key")

        // Act
        let result: Bool? = sut.get(forKey: "test_key") as? Bool

        // Assert
        XCTAssertEqual(result, false)
    }

    func test_get_withInteger_returnsInt() {
        // Arrange
        sut.set(42, forKey: "test_key")

        // Act
        let result: Int? = sut.get(forKey: "test_key") as? Int

        // Assert
        XCTAssertEqual(result, 42)
    }

    func test_get_withString_returnsString() {
        // Arrange
        sut.set("hello", forKey: "test_key")

        // Act
        let result: String? = sut.get(forKey: "test_key") as? String

        // Assert
        XCTAssertEqual(result, "hello")
    }

    // MARK: - Delete Tests

    func test_delete_existingKey_returnsTrue() {
        // Arrange
        sut.set("value_to_delete", forKey: "test_key")

        // Act
        let result: Bool = sut.delete(forKey: "test_key")

        // Assert
        XCTAssertTrue(result)
    }

    func test_delete_existingKey_removesData() {
        // Arrange
        sut.set("value_to_delete", forKey: "test_key")

        // Act
        sut.delete(forKey: "test_key")
        let retrieved: Any? = sut.get(forKey: "test_key")

        // Assert
        XCTAssertNil(retrieved)
    }

    func test_delete_nonExistentKey_returnsTrue() {
        // Arrange
        let nonExistentKey: String = "never_saved_key"

        // Act
        let result: Bool = sut.delete(forKey: nonExistentKey)

        // Assert
        XCTAssertTrue(result)
    }

    // MARK: - API Key Convenience Methods Tests

    func test_saveAPIKey_withValidKey_returnsTrue() {
        // Arrange
        let apiKey: String = "sk-ant-api03-test-key"

        // Act
        let result: Bool = sut.saveAPIKey(apiKey)

        // Assert
        XCTAssertTrue(result)
    }

    func test_retrieveAPIKey_afterSave_returnsKey() {
        // Arrange
        let apiKey: String = "sk-ant-api03-test-key"
        sut.saveAPIKey(apiKey)

        // Act
        let retrieved: String? = sut.retrieveAPIKey()

        // Assert
        XCTAssertEqual(retrieved, apiKey)
    }

    func test_retrieveAPIKey_withNoKey_returnsNil() {
        // Arrange - ensure no key exists
        sut.deleteAPIKey()

        // Act
        let result: String? = sut.retrieveAPIKey()

        // Assert
        XCTAssertNil(result)
    }

    func test_hasAPIKey_afterSave_returnsTrue() {
        // Arrange
        sut.saveAPIKey("sk-ant-api03-test-key")

        // Act
        let result: Bool = sut.hasAPIKey

        // Assert
        XCTAssertTrue(result)
    }

    func test_hasAPIKey_withNoKey_returnsFalse() {
        // Arrange
        sut.deleteAPIKey()

        // Act
        let result: Bool = sut.hasAPIKey

        // Assert
        XCTAssertFalse(result)
    }

    func test_deleteAPIKey_afterSave_removesKey() {
        // Arrange
        sut.saveAPIKey("sk-ant-api03-test-key")

        // Act
        sut.deleteAPIKey()
        let retrieved: String? = sut.retrieveAPIKey()

        // Assert
        XCTAssertNil(retrieved)
    }

    // MARK: - Edge Cases

    func test_saveAPIKey_withWhitespace_trimsKey() {
        // Arrange
        let apiKeyWithWhitespace: String = "  sk-ant-api03-test-key  \n"

        // Act
        sut.saveAPIKey(apiKeyWithWhitespace)
        let retrieved: String? = sut.retrieveAPIKey()

        // Assert
        XCTAssertEqual(retrieved, "sk-ant-api03-test-key")
    }

    func test_set_overwritesExistingValue() {
        // Arrange
        sut.set("first_value", forKey: "test_key")
        sut.set("second_value", forKey: "test_key")

        // Act
        let retrieved: String? = sut.getString(forKey: "test_key")

        // Assert
        XCTAssertEqual(retrieved, "second_value")
    }

    // MARK: - Provider-specific API Key Tests

    func test_saveAPIKey_forSpecificProvider_savesCorrectly() {
        // Arrange
        let openAIKey = "sk-openai-test-key"
        let alanKey = "alan-client-id"

        // Act
        sut.saveAPIKey(openAIKey, for: .openai)
        sut.saveAPIKey(alanKey, for: .alan)

        // Assert
        XCTAssertEqual(sut.retrieveAPIKey(for: .openai), openAIKey)
        XCTAssertEqual(sut.retrieveAPIKey(for: .alan), alanKey)
    }

    func test_retrieveAPIKey_usesCurrentProvider() {
        // Arrange
        let openAIKey = "sk-openai-test-key"
        let alanKey = "alan-client-id"
        sut.saveAPIKey(openAIKey, for: .openai)
        sut.saveAPIKey(alanKey, for: .alan)

        // Act - Switch to OpenAI provider
        UserDefaults.standard.set("OpenAI", forKey: "selectedAIProvider")
        let retrievedOpenAI = sut.retrieveAPIKey()

        // Act - Switch to Alan provider
        UserDefaults.standard.set("Alan", forKey: "selectedAIProvider")
        let retrievedAlan = sut.retrieveAPIKey()

        // Assert
        XCTAssertEqual(retrievedOpenAI, openAIKey)
        XCTAssertEqual(retrievedAlan, alanKey)
    }
}
