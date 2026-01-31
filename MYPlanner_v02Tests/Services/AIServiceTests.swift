//
//  AIServiceTests.swift
//  MYPlanner_v02Tests
//
//  AIService unit tests
//

import XCTest
@testable import MYPlanner_v02

// MARK: - Mock Classes

class MockURLSession: URLSessionProtocol {
    var mockData: Data?
    var mockResponse: URLResponse?
    var mockError: Error?

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        if let error = mockError {
            throw error
        }

        let data: Data = mockData ?? Data()
        let response: URLResponse = mockResponse ?? HTTPURLResponse(
            url: request.url!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!

        return (data, response)
    }
}

// MARK: - AIService Tests

final class AIServiceTests: XCTestCase {

    var sut: AIService!
    var mockSession: MockURLSession!
    var testKeychain: KeychainService!

    override func setUp() {
        super.setUp()
        mockSession = MockURLSession()
        // Use real KeychainService with test service identifier
        testKeychain = KeychainService(service: "com.myplanner.test")
        testKeychain.saveAPIKey("test-api-key-12345")
        // Set default provider to Alan for tests (uses existing response format)
        UserDefaults.standard.set("Alan", forKey: "selectedAIProvider")
        sut = AIService(session: mockSession, keychain: testKeychain)
    }

    override func tearDown() {
        testKeychain.deleteAPIKey()
        UserDefaults.standard.removeObject(forKey: "selectedAIProvider")
        sut = nil
        mockSession = nil
        testKeychain = nil
        super.tearDown()
    }

    // MARK: - Initialization Tests

    func test_init_withDependencies_succeeds() {
        // Assert
        XCTAssertNotNil(sut)
    }

    // MARK: - Generate Expression Tests

    func test_generateExpression_withValidInput_returnsExpression() async throws {
        // Arrange
        let mockResponseJSON: String = """
        {
            "content": [
                {
                    "type": "text",
                    "text": "I need to prepare for the meeting."
                }
            ]
        }
        """
        mockSession.mockData = mockResponseJSON.data(using: .utf8)

        // Act
        let result: String = try await sut.generateExpression(for: "회의 준비")

        // Assert
        XCTAssertEqual(result, "I need to prepare for the meeting.")
    }

    func test_generateExpression_withNoAPIKey_throwsError() async {
        // Arrange
        testKeychain.deleteAPIKey()
        sut = AIService(session: mockSession, keychain: testKeychain)

        // Act & Assert
        do {
            _ = try await sut.generateExpression(for: "회의 준비")
            XCTFail("Expected error to be thrown")
        } catch AIServiceError.noAPIKey {
            // Success - expected error
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_generateExpression_withNetworkError_throwsError() async {
        // Arrange
        mockSession.mockError = URLError(.notConnectedToInternet)

        // Act & Assert
        do {
            _ = try await sut.generateExpression(for: "회의 준비")
            XCTFail("Expected error to be thrown")
        } catch is URLError {
            // Success - expected error
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_generateExpression_with401Error_throwsAPIError() async {
        // Arrange
        mockSession.mockResponse = HTTPURLResponse(
            url: URL(string: "https://api.example.com")!,
            statusCode: 401,
            httpVersion: nil,
            headerFields: nil
        )
        mockSession.mockData = """
        {"error": {"message": "Invalid API key"}}
        """.data(using: .utf8)

        // Act & Assert
        do {
            _ = try await sut.generateExpression(for: "테스트")
            XCTFail("Expected error")
        } catch AIServiceError.apiError(let message) {
            XCTAssertTrue(message.contains("401"))
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_generateExpression_withEmptyData_throwsInvalidResponse() async {
        // Arrange - empty data should throw invalidResponse
        mockSession.mockData = Data()

        // Act & Assert
        do {
            _ = try await sut.generateExpression(for: "테스트")
            XCTFail("Expected error")
        } catch AIServiceError.invalidResponse {
            // Success - expected error
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_generateExpression_withPlainText_returnsText() async throws {
        // Arrange - plain text is accepted as valid response (fallback behavior)
        mockSession.mockData = "This is a plain text response".data(using: .utf8)

        // Act
        let result: String = try await sut.generateExpression(for: "테스트")

        // Assert - plain text should be returned as-is
        XCTAssertEqual(result, "This is a plain text response")
    }

    func test_generateExpression_withEmptyContent_throwsInvalidResponse() async {
        // Arrange
        let mockResponseJSON: String = """
        {
            "content": []
        }
        """
        mockSession.mockData = mockResponseJSON.data(using: .utf8)

        // Act & Assert
        do {
            _ = try await sut.generateExpression(for: "테스트")
            XCTFail("Expected error")
        } catch AIServiceError.invalidResponse {
            // Success - expected error
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // MARK: - Response Format Tests

    func test_generateExpression_withAnswerField_returnsText() async throws {
        // Arrange
        let mockResponseJSON: String = """
        {
            "answer": "Here is my answer."
        }
        """
        mockSession.mockData = mockResponseJSON.data(using: .utf8)

        // Act
        let result: String = try await sut.generateExpression(for: "테스트")

        // Assert
        XCTAssertEqual(result, "Here is my answer.")
    }

    func test_generateExpression_withResponseField_returnsText() async throws {
        // Arrange
        let mockResponseJSON: String = """
        {
            "response": "Here is the response."
        }
        """
        mockSession.mockData = mockResponseJSON.data(using: .utf8)

        // Act
        let result: String = try await sut.generateExpression(for: "테스트")

        // Assert
        XCTAssertEqual(result, "Here is the response.")
    }

    func test_generateExpression_withMessageField_returnsText() async throws {
        // Arrange
        let mockResponseJSON: String = """
        {
            "message": "Here is the message."
        }
        """
        mockSession.mockData = mockResponseJSON.data(using: .utf8)

        // Act
        let result: String = try await sut.generateExpression(for: "테스트")

        // Assert
        XCTAssertEqual(result, "Here is the message.")
    }

    // MARK: - Generate Expressions (Multiple) Tests

    func test_generateExpressions_withMultipleLines_returnsArray() async throws {
        // Arrange
        let mockResponseJSON: String = """
        {
            "content": "1. I need to prepare for the meeting.\\n2. Let me get ready for the presentation.\\n3. I have an important task today."
        }
        """
        mockSession.mockData = mockResponseJSON.data(using: .utf8)

        // Act
        let result: [String] = try await sut.generateExpressions(for: "회의 준비", count: 3)

        // Assert
        XCTAssertEqual(result.count, 3)
        XCTAssertEqual(result[0], "I need to prepare for the meeting.")
        XCTAssertEqual(result[1], "Let me get ready for the presentation.")
        XCTAssertEqual(result[2], "I have an important task today.")
    }

    func test_generateExpressions_withBulletPoints_returnsCleanedArray() async throws {
        // Arrange
        let mockResponseJSON: String = """
        {
            "content": "- First expression\\n- Second expression\\n- Third expression"
        }
        """
        mockSession.mockData = mockResponseJSON.data(using: .utf8)

        // Act
        let result: [String] = try await sut.generateExpressions(for: "테스트", count: 3)

        // Assert
        XCTAssertEqual(result.count, 3)
        XCTAssertEqual(result[0], "First expression")
        XCTAssertEqual(result[1], "Second expression")
        XCTAssertEqual(result[2], "Third expression")
    }

    func test_generateExpressions_withFewerThanRequested_returnsAvailable() async throws {
        // Arrange
        let mockResponseJSON: String = """
        {
            "content": "Only one expression"
        }
        """
        mockSession.mockData = mockResponseJSON.data(using: .utf8)

        // Act
        let result: [String] = try await sut.generateExpressions(for: "테스트", count: 5)

        // Assert
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result[0], "Only one expression")
    }

    // MARK: - Error Description Tests

    func test_aiServiceError_noAPIKey_hasDescription() {
        // Arrange
        let error: AIServiceError = .noAPIKey

        // Assert
        XCTAssertEqual(error.errorDescription, "API key not configured")
    }

    func test_aiServiceError_invalidResponse_hasDescription() {
        // Arrange
        let error: AIServiceError = .invalidResponse

        // Assert
        XCTAssertEqual(error.errorDescription, "Invalid response from server")
    }

    func test_aiServiceError_apiError_hasDescription() {
        // Arrange
        let error: AIServiceError = .apiError("Custom error message")

        // Assert
        XCTAssertEqual(error.errorDescription, "Custom error message")
    }

    // MARK: - OpenAI Response Format Tests

    func test_generateExpression_withOpenAIFormat_returnsText() async throws {
        // Arrange - Set provider to OpenAI
        UserDefaults.standard.set("OpenAI", forKey: "selectedAIProvider")
        sut = AIService(session: mockSession, keychain: testKeychain)

        let mockResponseJSON: String = """
        {
            "choices": [
                {
                    "message": {
                        "content": "This is an OpenAI response."
                    }
                }
            ]
        }
        """
        mockSession.mockData = mockResponseJSON.data(using: .utf8)

        // Act
        let result: String = try await sut.generateExpression(for: "테스트")

        // Assert
        XCTAssertEqual(result, "This is an OpenAI response.")
    }
}
