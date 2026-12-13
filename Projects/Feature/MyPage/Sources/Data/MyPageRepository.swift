//
//  MyPageRepository.swift
//  MyPage
//
//  Created by 김동준 on 7/16/26.
//

import CommonDomain
import CoreNetworkInterface

public struct MyPageRepository: MyPageRepositoryProtocol {
    private let network: CoreNetworkProtocol

    public init(network: CoreNetworkProtocol) {
        self.network = network
    }

    public func getMyPageProfile() async throws -> MyPageProfile {
        let endpoint = MyPageEndpoint.getMyPageProfile()
        let myPageProfileResponse: CoreNetworkResponse<MyPageProfileResponse> = try await network.request(
            endpoint
        )

        guard let myPageProfile = myPageProfileResponse.result?.toDomain() else {
            throw NetworkError.invalidResponse
        }

        return myPageProfile
    }

    public func updateMyPageProfile(
        _ request: MyPageProfileUpdateRequest
    ) async throws {
        let endpoint = MyPageEndpoint.patchMyPageProfile(request: request)
        let _: CoreNetworkResponse<CoreNetworkEmptyResponse> = try await network.request(
            endpoint
        )
    }

    public func getWeightRecord() async throws -> WeightRecord {
        let endpoint = MyPageEndpoint.getWeightHistory()
        let response: CoreNetworkResponse<WeightRecordResponse> = try await network.request(
            endpoint
        )

        guard let weightRecord = response.result?.toDomain() else {
            throw NetworkError.invalidResponse
        }

        return weightRecord
    }

    public func postRecordWeight(recordedOn: String, weightKg: Double) async throws {
        let request = WeightRecordRequest(
            recordedOn: recordedOn,
            weightKg: weightKg
        )
        let endpoint = MyPageEndpoint.postWeight(request: request)
        let _ : CoreNetworkResponse<CoreNetworkEmptyResponse> = try await network.request(
            endpoint
        )
    }

    /// 변경된 목표 체중을 돌려줍니다. 응답에 값이 없으면 요청한 값을 그대로 씁니다.
    public func patchTargetWeight(_ targetWeightKg: Double) async throws -> Double {
        let endpoint = MyPageEndpoint.patchTargetWeight(
            request: TargetWeightUpdateRequest(targetWeightKg: targetWeightKg)
        )
        let response: CoreNetworkResponse<TargetWeightUpdateResponse> = try await network.request(
            endpoint
        )

        return response.result?.targetWeightKg ?? targetWeightKg
    }

    public func postFeedback(type: FeedbackType, content: String) async throws {
        let endpoint = MyPageEndpoint.postFeedback(
            request: FeedbackCreateRequest(feedbackType: type, content: content)
        )
        let _: CoreNetworkResponse<CoreNetworkEmptyResponse> = try await network.request(
            endpoint
        )
    }

    public func getNotices(cursor: Int?, size: Int) async throws -> NoticePage {
        let endpoint = MyPageEndpoint.getNotices(cursor: cursor, size: size)
        let response: CoreNetworkResponse<NoticeListResponse> = try await network.request(
            endpoint
        )

        guard let result = response.result else {
            throw NetworkError.invalidResponse
        }

        return result.toDomain()
    }

    public func getNoticeDetail(noticeId: Int) async throws -> NoticeDetail {
        let endpoint = MyPageEndpoint.getNoticeDetail(noticeId: noticeId)
        let response: CoreNetworkResponse<NoticeDetailResponse> = try await network.request(
            endpoint
        )

        guard let notice = response.result?.toDomain() else {
            throw NetworkError.invalidResponse
        }

        return notice
    }
}
