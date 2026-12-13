//
//  FeedChatUseCase.swift
//  Feed
//
//  Created by Jaewift on 11/11/26.
//

import CommonDomain

public struct FeedChatUseCase {
    /// 기록 목록을 끝까지 받을 때 무한 반복을 막기 위한 최대 요청 횟수입니다.
    private static let maxRecordPageRequests = 10

    private let chatRepository: FeedChatRepositoryProtocol
    private let feedRepository: FeedRepositoryProtocol

    public init(
        chatRepository: FeedChatRepositoryProtocol,
        feedRepository: FeedRepositoryProtocol
    ) {
        self.chatRepository = chatRepository
        self.feedRepository = feedRepository
    }

    /// 해당 날짜에 그룹에 올라온 피드를 모두 받아옵니다.
    public func fetchDayRecords(
        groupId: Int,
        date: String,
        myMemberId: Int?,
        size: Int = 20
    ) async throws -> [FeedRecordDetail] {
        try await fetchAllRecordPages(myMemberId: myMemberId) { cursor in
            try await feedRepository.getRecords(
                groupId: groupId,
                date: date,
                cursor: cursor,
                size: size
            )
        }
    }

    /// 알림처럼 날짜 없이 기록만 알 때 씁니다.
    /// 해당 기록이 올라온 날의 그룹 피드를 모두 받아옵니다.
    /// 대상 기록이 없으면(삭제 등) 다른 사람 기록을 대신 보여주지 않도록 `NetworkError.notFound`를 던집니다.
    public func fetchRecordDetail(
        groupId: Int,
        recordId: Int,
        myMemberId: Int?,
        size: Int = 20
    ) async throws -> [FeedRecordDetail] {
        let records = try await fetchAllRecordPages(myMemberId: myMemberId) { cursor in
            try await chatRepository.getRecordDetail(
                groupId: groupId,
                recordId: recordId,
                cursor: cursor,
                size: size
            )
        }

        guard records.contains(where: { $0.recordId == recordId }) else {
            throw NetworkError.notFound
        }
        return records
    }

    public func fetchComments(
        groupId: Int,
        recordId: Int,
        size: Int = 50
    ) async throws -> FeedCommentPage {
        try await chatRepository.getComments(
            groupId: groupId,
            recordId: recordId,
            cursor: nil,
            size: size
        )
    }

    /// 댓글을 보냅니다. 이모지는 `content` 안에 `:mody-id:` 토큰으로 들어 있습니다.
    public func sendComment(
        groupId: Int,
        recordId: Int,
        content: String
    ) async throws {
        try await chatRepository.postComment(
            groupId: groupId,
            recordId: recordId,
            content: content
        )
    }

    public func deleteComment(
        groupId: Int,
        recordId: Int,
        commentId: Int
    ) async throws {
        try await chatRepository.deleteComment(
            groupId: groupId,
            recordId: recordId,
            commentId: commentId
        )
    }

    private func fetchAllRecordPages(
        myMemberId: Int?,
        fetchPage: (_ cursor: Int?) async throws -> FeedRecordPage
    ) async throws -> [FeedRecordDetail] {
        var records: [FeedRecord] = []
        var recordIDs = Set<Int>()
        var cursor: Int?

        for _ in 0..<Self.maxRecordPageRequests {
            let page = try await fetchPage(cursor)
            records += page.records.filter { recordIDs.insert($0.recordId).inserted }

            guard page.hasNext,
                  let nextCursor = page.nextCursor,
                  nextCursor != cursor else {
                break
            }
            cursor = nextCursor
        }

        return records.map { FeedRecordDetail(record: $0, myMemberId: myMemberId) }
    }

    public func reportComment(
        groupId: Int,
        recordId: Int,
        commentId: Int
    ) async throws {
        try await chatRepository.reportComment(
            groupId: groupId,
            recordId: recordId,
            commentId: commentId
        )
    }
}
