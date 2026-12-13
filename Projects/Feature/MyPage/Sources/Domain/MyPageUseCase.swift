//
//  MyPageUseCase.swift
//  MyPage
//
//  Created by 김동준 on 7/16/26.
//

import CommonDomain

public struct MyPageUseCase {
    private let myPageRepository: MyPageRepositoryProtocol

    public init(myPageRepository: MyPageRepositoryProtocol) {
        self.myPageRepository = myPageRepository
    }

    public func fetchMyPageProfile() async throws -> MyPageProfile {
        try await myPageRepository.getMyPageProfile()
    }

    public func updateMyPageProfile(_ request: MyPageProfileUpdateRequest) async throws {
        try await myPageRepository.updateMyPageProfile(request)
    }

    public func getWeightRecord() async throws -> WeightRecord {
        try await myPageRepository.getWeightRecord()
    }

    public func recordWeight(recordedOn: String, weightKg: Double) async throws {
        try await myPageRepository.postRecordWeight(
            recordedOn: recordedOn,
            weightKg: weightKg
        )
    }

    public func updateTargetWeight(_ targetWeightKg: Double) async throws -> Double {
        try await myPageRepository.patchTargetWeight(targetWeightKg)
    }

    public func sendFeedback(type: FeedbackType, content: String) async throws {
        try await myPageRepository.postFeedback(type: type, content: content)
    }

    public func fetchNotices(cursor: Int?, size: Int) async throws -> NoticePage {
        try await myPageRepository.getNotices(cursor: cursor, size: size)
    }

    public func fetchNoticeDetail(noticeId: Int) async throws -> NoticeDetail {
        try await myPageRepository.getNoticeDetail(noticeId: noticeId)
    }
}
