//
//  AudioRecordingServiceTests.swift
//  MYPlanner_v02Tests
//
//  Unit tests for AudioRecordingService
//

import XCTest
@testable import MYPlanner_v02

@MainActor
final class AudioRecordingServiceTests: XCTestCase {

    var sut: AudioRecordingService!

    override func setUp() async throws {
        sut = AudioRecordingService()
    }

    override func tearDown() async throws {
        if sut.isRecording {
            sut.stopRecording()
        }
        sut = nil
    }

    // MARK: - Initial State Tests

    func testInitialState_isNotRecording() async {
        XCTAssertFalse(sut.isRecording)
    }

    func testInitialState_hasDefaultAudioSamples() async {
        XCTAssertEqual(sut.audioSamples.count, 33)
        XCTAssertTrue(sut.audioSamples.allSatisfy { $0 == 0 })
    }

    func testInitialState_recordingDurationIsZero() async {
        XCTAssertEqual(sut.recordingDuration, 0)
    }

    // MARK: - Recording State Tests

    func testStartRecording_withoutPermission_doesNotRecord() async {
        // Without granting permission, recording should not start
        // Note: In unit tests, permission is typically not granted
        sut.startRecording()

        // If permission not granted, isRecording should remain false
        if !sut.permissionGranted {
            XCTAssertFalse(sut.isRecording)
        }
    }

    func testStopRecording_resetsState() async {
        // Even if not recording, stopRecording should be safe to call
        sut.stopRecording()

        XCTAssertFalse(sut.isRecording)
        XCTAssertTrue(sut.audioSamples.allSatisfy { $0 == 0 })
    }

    // MARK: - Recording URL Tests

    func testGetRecordingURL_initiallyNil() async {
        XCTAssertNil(sut.getRecordingURL())
    }

    func testGetRecordingDuration_initiallyZero() async {
        XCTAssertEqual(sut.getRecordingDuration(), 0)
    }
}
