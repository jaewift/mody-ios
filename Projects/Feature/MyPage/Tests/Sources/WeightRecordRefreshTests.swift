//
//  WeightRecordRefreshTests.swift
//  MyPageTests
//
//  Created by Jaewift on 12/21/26.
//

import ComposableArchitecture
import CommonDomain
import CoreAnalyticsInterface
import CoreAuthInterface
import XCTest
@testable import MyPage

@MainActor
final class WeightRecordRefreshTests: XCTestCase {
    func testRecordingWeightRefetchesWeightRecordSoPreviousWeightUpdates() async {
        // Arrange
        let beforeRecord = WeightRecord(startWeightKg: 60, currentWeightKg: 58, targetWeightKg: 50)
        let afterRecord = WeightRecord(startWeightKg: 58, currentWeightKg: 57, targetWeightKg: 50)
        var state = MyPageFeature.State(defaultAvatar: .random())
        state.weightRecord = beforeRecord
        let store = makeStore(initialState: state, refetchedWeightRecord: afterRecord)
        store.exhaustivity = .off

        // Act
        await store.send(.weightRecordSucceeded(57))

        // Assert
        await store.receive(\.weightRecordFetched)
        XCTAssertEqual(store.state.weightRecord, afterRecord)
        await store.finish()
    }
}

private extension WeightRecordRefreshTests {
    func makeStore(
        initialState: MyPageFeature.State,
        refetchedWeightRecord: WeightRecord
    ) -> TestStoreOf<MyPageFeature> {
        let repository = MyPageRepositoryStub(weightRecord: refetchedWeightRecord)

        return TestStore(initialState: initialState) {
            MyPageFeature(
                authUseCase: AuthUseCaseStub(),
                myPageUseCase: MyPageUseCase(myPageRepository: repository),
                analyticsUseCase: AnalyticsUseCaseStub(),
                router: { _ in },
                output: { _ in }
            )
        }
    }
}

private struct StubError: Error {}

private struct MyPageRepositoryStub: MyPageRepositoryProtocol {
    let weightRecord: WeightRecord

    func getMyPageProfile() async throws -> MyPageProfile { throw StubError() }
    func updateMyPageProfile(_ request: MyPageProfileUpdateRequest) async throws {}
    func getWeightRecord() async throws -> WeightRecord { weightRecord }
    func postRecordWeight(recordedOn: String, weightKg: Double) async throws {}
    func patchTargetWeight(_ targetWeightKg: Double) async throws -> Double { targetWeightKg }
    func postFeedback(type: FeedbackType, content: String) async throws {}
    func getNotices(cursor: Int?, size: Int) async throws -> NoticePage { throw StubError() }
    func getNoticeDetail(noticeId: Int) async throws -> NoticeDetail { throw StubError() }
}

private struct AuthUseCaseStub: AuthUseCaseProtocol {
    func signIn(loginType: SocialLoginType, accessToken: String) async throws -> AuthSession {
        throw StubError()
    }

    func getUserInfo(needUpdateKeyChain: Bool) async throws -> UserInfo {
        throw StubError()
    }

    func logout() async throws {}
    func deleteAccount() async throws {}
    func getSocialLoginType() -> SocialLoginType? { nil }
}

private struct AnalyticsUseCaseStub: AnalyticsUseCaseProtocol {
    func setUserID(_ userID: String) {}
    func setUserNickname(_ nickname: String) {}
    func reset() {}
    func log(_ event: AmplitudeLogEvent) {}
    func log(_ event: GoogleAnalyticsEvent) {}
    func viewDidLoad(screenName: String) {}
}
