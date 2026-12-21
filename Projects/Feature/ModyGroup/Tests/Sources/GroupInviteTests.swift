//
//  GroupInviteTests.swift
//  ModyGroupTests
//
//  Created by Jaewift on 12/13/26.
//

import ComposableArchitecture
import CommonDomain
import CoreAnalyticsInterface
import Foundation
import ModyGroupInterface
import XCTest
@testable import ModyGroup

@MainActor
final class GroupInviteTests: XCTestCase {
    func testParsesInviteCodeFromKakaoLinkQuery() throws {
        let url = try XCTUnwrap(URL(string: "kakaoabc123://kakaolink?inviteCode=AB12CD34"))

        XCTAssertEqual(GroupInviteLink.inviteCode(from: url), "AB12CD34")
    }

    func testParsesBareInviteCodeQuery() throws {
        let url = try XCTUnwrap(URL(string: "kakaoabc123://kakaolink?AB12CD34"))

        XCTAssertEqual(GroupInviteLink.inviteCode(from: url), "AB12CD34")
    }

    func testIgnoresKakaoLoginAndUnrelatedLinks() throws {
        let loginURL = try XCTUnwrap(URL(string: "kakaoabc123://oauth?code=AB12CD34"))
        let otherURL = try XCTUnwrap(URL(string: "https://dev-mody.store/groups/1"))

        XCTAssertNil(GroupInviteLink.inviteCode(from: loginURL))
        XCTAssertNil(GroupInviteLink.inviteCode(from: otherURL))
    }

    func testRejectsMalformedInviteCode() throws {
        let shortURL = try XCTUnwrap(URL(string: "kakaoabc123://kakaolink?inviteCode=AB12"))
        let symbolURL = try XCTUnwrap(URL(string: "kakaoabc123://kakaolink?inviteCode=AB12CD3%21"))
        let emptyURL = try XCTUnwrap(URL(string: "kakaoabc123://kakaolink"))

        XCTAssertNil(GroupInviteLink.inviteCode(from: shortURL))
        XCTAssertNil(GroupInviteLink.inviteCode(from: symbolURL))
        XCTAssertNil(GroupInviteLink.inviteCode(from: emptyURL))
    }

    func testParticipateScreenStartsWithInviteCodeFromLink() {
        let state = ModyGroupRootFeature.State(
            entryPoint: .main,
            entrySource: .inviteLink,
            showSignUpDoneContents: false,
            initialScreen: .participate(inviteCode: "AB12CD34")
        )

        XCTAssertEqual(state.groupParticipateState.inviteCode, "AB12CD34")
        XCTAssertTrue(state.groupParticipateState.isParticipateButtonEnabled)
    }

    func testParticipateScreenStartsEmptyWithoutInviteCode() {
        let state = ModyGroupRootFeature.State(
            entryPoint: .root,
            entrySource: .signup,
            showSignUpDoneContents: true,
            initialScreen: .participate()
        )

        XCTAssertEqual(state.groupParticipateState.inviteCode, "")
    }

    func testGroupLimitExceededShowsInlineErrorAndAlert() async {
        let store = TestStore(
            initialState: GroupParticipateFeature.State(
                entrySource: .feed,
                showSignUpDoneContents: false,
                showsBackButton: false
            )
        ) {
            GroupParticipateFeature(
                groupUseCase: GroupInviteUseCaseStub(),
                analyticsUseCase: GroupInviteAnalyticsUseCaseStub()
            )
        }
        store.exhaustivity = .off

        await store.send(.joinGroupFailure(.serverError(code: "GROUP304", message: nil, fallback: .unknown), code: ""))
        await store.receive(\.showAlert) {
            $0.alertCase = .groupLimitExceeded
            $0.joinError = .groupLimitExceeded
        }
        await store.finish()
    }
}

private struct GroupInviteUseCaseStub: GroupUseCaseProtocol {
    func createGroup(name: String) async throws -> String { "ABCDEFGH" }
    func joinGroup(code: String) async throws {}
    func getGroups() async throws -> [GroupModel] { [] }
    func exitGroup(groupId: Int) async throws {}
    func updateGroupOrder(groupIds: [Int]) async throws {}
}

private struct GroupInviteAnalyticsUseCaseStub: AnalyticsUseCaseProtocol {
    func setUserID(_ userID: String) {}
    func setUserNickname(_ nickname: String) {}
    func reset() {}
    func log(_ event: AmplitudeLogEvent) {}
    func log(_ event: GoogleAnalyticsEvent) {}
    func viewDidLoad(screenName: String) {}
}
