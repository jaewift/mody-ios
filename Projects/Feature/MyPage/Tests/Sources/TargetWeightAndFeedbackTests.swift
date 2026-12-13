//
//  TargetWeightAndFeedbackTests.swift
//  MyPageTests
//
//  Created by Jaewift on 12/13/26.
//

import Foundation
import XCTest
@testable import MyPage

final class TargetWeightAndFeedbackTests: XCTestCase {
    func testTargetWeightEndpointPatchesTargetWeightPath() throws {
        let endpoint = MyPageEndpoint.patchTargetWeight(
            request: TargetWeightUpdateRequest(targetWeightKg: 50)
        )
        let json = try encodedJSON(endpoint.bodyParameters)

        XCTAssertEqual(endpoint.path, "api/v1/mypage/target-weight")
        XCTAssertEqual(endpoint.method, .PATCH)
        XCTAssertEqual(json["targetWeightKg"] as? Double, 50)
    }

    func testFeedbackEndpointPostsTypeAndContent() throws {
        let endpoint = MyPageEndpoint.postFeedback(
            request: FeedbackCreateRequest(feedbackType: .bug, content: "앱이 멈춰요")
        )
        let json = try encodedJSON(endpoint.bodyParameters)

        XCTAssertEqual(endpoint.path, "api/v1/mypage/feedbacks")
        XCTAssertEqual(endpoint.method, .POST)
        XCTAssertEqual(json["feedbackType"] as? String, "BUG")
        XCTAssertEqual(json["content"] as? String, "앱이 멈춰요")
    }

    func testFeedbackTypesMatchServerValuesInDisplayOrder() {
        XCTAssertEqual(
            FeedbackType.allCases.map(\.rawValue),
            ["IMPROVEMENT", "FEATURE_REQUEST", "BUG", "OTHER"]
        )
    }

    func testFeedbackStartsWithImprovementSelectedAndCannotSendEmptyContent() {
        let state = FeedbackFeature.State()

        XCTAssertEqual(state.selectedType, .improvement)
        XCTAssertFalse(state.canSend)
    }

    func testFeedbackCannotSendWhitespaceOnlyContent() {
        var state = FeedbackFeature.State()
        state.content = "  \n "

        XCTAssertFalse(state.canSend)
    }

    func testFeedbackCanSendWhenContentIsWritten() {
        var state = FeedbackFeature.State()
        state.content = "모디가 좋아요"

        XCTAssertTrue(state.canSend)
    }

    func testFeedbackLimitsContentLength() {
        let longText = String(repeating: "가", count: FeedbackFeature.State.maxContentLength + 10)

        XCTAssertEqual(
            FeedbackFeature.State.limitedContent(longText).count,
            FeedbackFeature.State.maxContentLength
        )
    }

    func testTargetWeightSheetStartsAtCurrentTargetWithinSelectableRange() {
        XCTAssertEqual(TargetWeightFeature.State(targetWeight: 50.4).targetWeightKg, 50)
        XCTAssertEqual(TargetWeightFeature.State(targetWeight: 5).targetWeightKg, 20)
        XCTAssertEqual(TargetWeightFeature.State(targetWeight: 500).targetWeightKg, 150)
    }
}

private extension TargetWeightAndFeedbackTests {
    func encodedJSON(_ body: Encodable?) throws -> [String: Any] {
        let body = try XCTUnwrap(body)
        return try XCTUnwrap(
            JSONSerialization.jsonObject(with: JSONEncoder().encode(body)) as? [String: Any]
        )
    }
}
