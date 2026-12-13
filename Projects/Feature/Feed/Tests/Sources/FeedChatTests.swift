//
//  FeedChatTests.swift
//  FeedTests
//
//  Created by Jaewift on 11/11/26.
//

import Foundation
import XCTest
import CommonDomain
import CoreAuthInterface
import CoreNetworkInterface
import FeedInterface
@testable import Feed

final class FeedChatTests: XCTestCase {
    func testCommentResponseMapsCreatedAtToHourMinute() throws {
        let data = Data("""
        {
          "comments": [
            {
              "commentId": 1,
              "nickname": "예은",
              "content": "파이팅",
              "createdAt": "2026-11-11T13:50:12.123",
              "isMine": true
            },
            { "content": "commentId 없음" }
          ],
          "nextCursor": null,
          "hasNext": false
        }
        """.utf8)

        let page = try JSONDecoder().decode(FeedCommentListResponse.self, from: data).toDomain()

        XCTAssertEqual(page.comments.count, 1)
        XCTAssertEqual(page.comments.first?.createdTime, "13:50")
        XCTAssertEqual(page.comments.first?.nickname, "예은")
        XCTAssertEqual(page.comments.first?.isMine, true)
    }

    func testCommentResponseMapsEmojiOnlyAndKeepsInlineTokensInContent() throws {
        let data = Data("""
        {
          "comments": [
            { "commentId": 1, "content": "", "emojiId": "fire", "emojiOnly": true },
            { "commentId": 2, "content": "오늘도 :mody-fire: 화이팅", "emojiId": null, "emojiOnly": false },
            { "commentId": 3, "content": "", "emojiId": "unknown", "emojiOnly": true },
            { "commentId": 4, "content": "", "emojiId": "clap" }
          ]
        }
        """.utf8)

        let comments = try JSONDecoder().decode(FeedCommentListResponse.self, from: data).toDomain().comments

        XCTAssertEqual(comments.map(\.emoji), [.fire, nil, nil, .clap])
        XCTAssertEqual(comments.map(\.content), ["", "오늘도 :mody-fire: 화이팅", ":mody-unknown:", ""])
    }

    func testParserSplitsKnownTokensAndKeepsUnknownTokensAsText() {
        XCTAssertEqual(
            FeedCommentContentParser.segments(from: "오늘도 :mody-fire: 화이팅:mody-clap::mody-x::mody-run:"),
            [.text("오늘도 "), .emoji(.fire), .text(" 화이팅"), .emoji(.clap), .text(":mody-x:"), .emoji(.run)]
        )
        XCTAssertEqual(FeedCommentContentParser.segments(from: "시간 12:30 :mody-"), [.text("시간 12:30 :mody-")])
        XCTAssertEqual(FeedCommentContentParser.singleEmoji(in: ":mody-heart:"), .heart)
        XCTAssertNil(FeedCommentContentParser.singleEmoji(in: ":mody-heart: 고마워"))
    }

    func testFormatterRestoresTokensFromEmojiImages() {
        let content = "오늘도 :mody-fire: 화이팅:mody-clap::mody-x:"
        let attributedText = FeedCommentContentFormatter.attributedString(
            from: FeedCommentContentParser.segments(from: content),
            attributes: [:]
        )

        XCTAssertEqual(FeedCommentContentFormatter.content(from: attributedText), content)
    }

    func testCommentCreateBodySendsContentOnly() throws {
        let body = try JSONSerialization.jsonObject(
            with: JSONEncoder().encode(FeedCommentCreateBody(content: "화이팅 :mody-clap:"))
        ) as? [String: Any]

        XCTAssertEqual(body?.keys.sorted(), ["content"])
        XCTAssertEqual(body?["content"] as? String, "화이팅 :mody-clap:")
    }

    @MainActor
    func testTappingEmojiWhileTypingAppendsTokenToText() {
        let reactor = makeReactor()
        _ = reactor.state

        reactor.action.onNext(.didChangeCommentText("화이팅"))
        reactor.action.onNext(.didTapEmoji(.fire))

        XCTAssertEqual(reactor.currentState.commentText, "화이팅:mody-fire:")
        XCTAssertTrue(reactor.currentState.pendingComments.isEmpty)
    }

    func testReportCommentEndpointPostsToCommentReportPath() {
        let endpoint = FeedChatEndpoint.reportComment(groupId: 1, recordId: 2, commentId: 3)

        XCTAssertEqual(endpoint.path, "api/v1/groups/1/records/2/comments/3/report")
        XCTAssertEqual(endpoint.method, .POST)
        XCTAssertNil(endpoint.bodyParameters)
    }

    func testRecordDetailEndpointRequestsRecordDetailPathWithPaging() {
        let endpoint = FeedChatEndpoint.getRecordDetail(groupId: 1, recordId: 2, cursor: 30, size: 20)

        XCTAssertEqual(endpoint.path, "api/v1/groups/1/records/2")
        XCTAssertEqual(endpoint.method, .GET)
        XCTAssertEqual(endpoint.queryParameters["cursor"], "30")
        XCTAssertEqual(endpoint.queryParameters["size"], "20")
    }

    func testRecordDetailResponseMapsRecordsAndPaging() throws {
        let data = Data("""
        {
          "totalCount": 2,
          "currentIndex": 1,
          "records": [
            {
              "recordId": 11,
              "recordType": "MEAL",
              "memberId": 7,
              "nickname": "예은",
              "recordedTime": "13:05:00",
              "menu": "계란",
              "imageUrl": "https://example.com/11.jpg",
              "displayImageUrl": "https://example.com/11-display.jpg",
              "isMine": false
            },
            {
              "recordId": 12,
              "recordType": "EXERCISE",
              "memberId": 8,
              "nickname": "재구",
              "recordedTime": "18:30:00",
              "exerciseDurationMinutes": 40,
              "exerciseName": "러닝",
              "imageUrl": "https://example.com/12.jpg",
              "isMine": true
            }
          ],
          "nextCursor": 12,
          "hasNext": true
        }
        """.utf8)

        let page = try JSONDecoder().decode(FeedRecordDetailResponse.self, from: data).toDomain()

        XCTAssertEqual(page.records.map(\.recordId), [11, 12])
        XCTAssertEqual(page.records.map(\.recordType), [.meal, .exercise])
        XCTAssertEqual(page.records.map(\.recordedTime), ["13:05", "18:30"])
        XCTAssertEqual(page.records.first?.imageUrl, "https://example.com/11.jpg")
        XCTAssertEqual(page.nextCursor, 12)
        XCTAssertTrue(page.hasNext)
    }

    func testFetchRecordDetailLoadsAllPagesAndMarksMyRecords() async throws {
        let chatRepository = FeedChatRepositoryMock(recordDetailPages: [
            nil: FeedRecordPage(
                records: [makeFeedRecord(id: 1, memberId: 7), makeFeedRecord(id: 2, memberId: 8)],
                nextCursor: 20,
                hasNext: true
            ),
            20: FeedRecordPage(
                records: [makeFeedRecord(id: 2, memberId: 8), makeFeedRecord(id: 3, memberId: 9)],
                nextCursor: nil,
                hasNext: false
            )
        ])
        let useCase = FeedChatUseCase(
            chatRepository: chatRepository,
            feedRepository: FeedRepositoryStub()
        )

        let records = try await useCase.fetchRecordDetail(groupId: 1, recordId: 2, myMemberId: 8)

        XCTAssertEqual(records.map(\.recordId), [1, 2, 3])
        XCTAssertEqual(records.map(\.isMine), [false, true, false])
    }

    func testFetchRecordDetailThrowsNotFoundWhenTargetRecordIsMissing() async {
        let chatRepository = FeedChatRepositoryMock(recordDetailPages: [
            nil: FeedRecordPage(
                records: [makeFeedRecord(id: 1, memberId: 7)],
                nextCursor: nil,
                hasNext: false
            )
        ])
        let useCase = FeedChatUseCase(
            chatRepository: chatRepository,
            feedRepository: FeedRepositoryStub()
        )

        do {
            _ = try await useCase.fetchRecordDetail(groupId: 1, recordId: 99, myMemberId: nil)
            XCTFail("대상 기록이 없으면 다른 기록을 대신 보여주지 않고 실패해야 합니다.")
        } catch {
            XCTAssertEqual(error as? NetworkError, .notFound)
        }
    }

    func testFetchRecordDetailPropagatesRepositoryError() async {
        let useCase = FeedChatUseCase(
            chatRepository: FeedChatRepositoryMock(),
            feedRepository: FeedRepositoryStub()
        )

        do {
            _ = try await useCase.fetchRecordDetail(groupId: 1, recordId: 2, myMemberId: nil)
            XCTFail("상세 조회 실패가 호출한 쪽으로 전달되어야 합니다.")
        } catch {
            XCTAssertEqual(error as? URLError, URLError(.unsupportedURL))
        }
    }

    func testInitialPageIndexFindsRequestedRecord() {
        XCTAssertEqual(FeedChatReactor.initialPageIndex(of: 3, in: makeRecords(ids: [1, 2, 3])), 2)
    }

    func testInitialPageIndexFallsBackToFirstPageWhenRecordIsMissing() {
        XCTAssertEqual(FeedChatReactor.initialPageIndex(of: 99, in: makeRecords(ids: [1, 2])), 0)
    }

    func testFetchDayRecordsLoadsAllPagesAndMarksMyRecords() async throws {
        let feedRepository = FeedRepositoryStub(pages: [
            nil: FeedRecordPage(
                records: [makeFeedRecord(id: 1, memberId: 7), makeFeedRecord(id: 2, memberId: 8)],
                nextCursor: 20,
                hasNext: true
            ),
            20: FeedRecordPage(
                records: [makeFeedRecord(id: 2, memberId: 8), makeFeedRecord(id: 3, memberId: 9)],
                nextCursor: nil,
                hasNext: false
            )
        ])
        let useCase = FeedChatUseCase(
            chatRepository: FeedChatRepositoryMock(),
            feedRepository: feedRepository
        )

        let records = try await useCase.fetchDayRecords(groupId: 1, date: "2026-11-11", myMemberId: 8)

        XCTAssertEqual(records.map(\.recordId), [1, 2, 3])
        XCTAssertEqual(records.map(\.isMine), [false, true, false])
    }

    @MainActor
    func testReducerIgnoresCommentsForNonCurrentRecord() {
        let reactor = makeReactor()
        var state = reactor.reduce(
            state: reactor.initialState,
            mutation: .setRecords(makeRecords(ids: [1, 2]))
        )
        state = reactor.reduce(state: state, mutation: .setCurrentPageIndex(1))

        let staleState = reactor.reduce(
            state: state,
            mutation: .setComments([makeComment(id: 1)], recordId: 1)
        )
        let freshState = reactor.reduce(
            state: state,
            mutation: .setComments([makeComment(id: 2)], recordId: 2)
        )

        XCTAssertTrue(staleState.comments.isEmpty)
        XCTAssertEqual(freshState.comments.map(\.commentId), [2])
    }

    @MainActor
    func testDeletingCommentIsHiddenAndRestoredOnFailure() {
        let reactor = makeReactor()
        var state = reactor.reduce(state: reactor.initialState, mutation: .setRecords(makeRecords(ids: [1])))
        state = reactor.reduce(
            state: state,
            mutation: .setComments([makeComment(id: 1), makeComment(id: 2)], recordId: 1)
        )

        let deletingState = reactor.reduce(
            state: state,
            mutation: .setCommentDeleting(commentId: 2, isDeleting: true)
        )
        XCTAssertEqual(deletingState.displayedComments.map(\.commentId), [1])

        let restoredState = reactor.reduce(
            state: deletingState,
            mutation: .setCommentDeleting(commentId: 2, isDeleting: false)
        )
        XCTAssertEqual(restoredState.displayedComments.map(\.commentId), [1, 2])
    }

    @MainActor
    func testDeletedCommentIsRemovedFromCache() {
        let reactor = makeReactor()
        var state = reactor.reduce(state: reactor.initialState, mutation: .setRecords(makeRecords(ids: [1])))
        state = reactor.reduce(state: state, mutation: .setComments([makeComment(id: 1)], recordId: 1))
        state = reactor.reduce(state: state, mutation: .setCommentDeleting(commentId: 1, isDeleting: true))
        state = reactor.reduce(state: state, mutation: .removeComment(commentId: 1, recordId: 1))

        XCTAssertTrue(state.comments.isEmpty)
        XCTAssertTrue(state.deletingCommentIds.isEmpty)
        XCTAssertTrue(state.isCommentEmpty)
    }

    @MainActor
    func testCommentEmptyStateAppearsOnlyAfterCommentsAreLoaded() {
        let reactor = makeReactor()
        var state = reactor.reduce(
            state: reactor.initialState,
            mutation: .setRecords(makeRecords(ids: [1]))
        )
        XCTAssertFalse(state.isCommentEmpty)

        state = reactor.reduce(state: state, mutation: .setComments([], recordId: 1))
        XCTAssertTrue(state.isCommentEmpty)

        state = reactor.reduce(
            state: state,
            mutation: .appendPendingComment(.init(recordId: 1, comment: makeComment(id: -10)))
        )
        XCTAssertFalse(state.isCommentEmpty)
    }

    @MainActor
    func testReturningToPreviousPageShowsCachedComments() {
        let reactor = makeReactor()
        var state = reactor.reduce(
            state: reactor.initialState,
            mutation: .setRecords(makeRecords(ids: [1, 2]))
        )
        state = reactor.reduce(state: state, mutation: .setComments([makeComment(id: 1)], recordId: 1))
        state = reactor.reduce(state: state, mutation: .setCurrentPageIndex(1))
        XCTAssertTrue(state.comments.isEmpty)

        state = reactor.reduce(state: state, mutation: .setCurrentPageIndex(0))
        XCTAssertEqual(state.comments.map(\.commentId), [1])
    }
}

extension FeedChatTests {
    @MainActor
    func testPendingCommentIsShownAfterServerCommentsForCurrentRecordOnly() {
        let reactor = makeReactor()
        var state = reactor.reduce(
            state: reactor.initialState,
            mutation: .setRecords(makeRecords(ids: [1, 2]))
        )
        state = reactor.reduce(state: state, mutation: .setComments([makeComment(id: 1)], recordId: 1))
        state = reactor.reduce(
            state: state,
            mutation: .appendPendingComment(.init(recordId: 1, comment: makeComment(id: -10)))
        )
        state = reactor.reduce(
            state: state,
            mutation: .appendPendingComment(.init(recordId: 2, comment: makeComment(id: -11)))
        )

        XCTAssertEqual(state.displayedComments.map(\.commentId), [1, -10])
    }

    @MainActor
    func testConfirmedPendingCommentIsReplacedByServerComments() {
        let reactor = makeReactor()
        var state = reactor.reduce(
            state: reactor.initialState,
            mutation: .setRecords(makeRecords(ids: [1]))
        )
        state = reactor.reduce(
            state: state,
            mutation: .appendPendingComment(.init(recordId: 1, comment: makeComment(id: -10)))
        )
        state = reactor.reduce(
            state: state,
            mutation: .appendPendingComment(.init(recordId: 1, comment: makeComment(id: -11)))
        )
        state = reactor.reduce(state: state, mutation: .confirmPendingComment(commentId: -10))
        state = reactor.reduce(state: state, mutation: .setComments([makeComment(id: 5)], recordId: 1))

        // 저장이 끝난 -10은 서버 목록(5)으로 대체되고, 아직 전송 중인 -11은 유지됩니다.
        XCTAssertEqual(state.displayedComments.map(\.commentId), [5, -11])
    }

    @MainActor
    func testFailedPendingCommentIsRemoved() {
        let reactor = makeReactor()
        var state = reactor.reduce(
            state: reactor.initialState,
            mutation: .setRecords(makeRecords(ids: [1]))
        )
        state = reactor.reduce(
            state: state,
            mutation: .appendPendingComment(.init(recordId: 1, comment: makeComment(id: -10)))
        )
        state = reactor.reduce(state: state, mutation: .removePendingComment(commentId: -10))

        XCTAssertTrue(state.displayedComments.isEmpty)
    }
}

private extension FeedChatTests {
    @MainActor
    func makeReactor() -> FeedChatReactor {
        FeedChatReactor(
            router: FeedChatRouterMock(),
            groupId: 1,
            date: "2026-11-11",
            recordId: 1,
            chatUseCase: FeedChatUseCase(
                chatRepository: FeedChatRepositoryMock(),
                feedRepository: FeedRepositoryStub()
            ),
            feedUseCase: FeedUseCase(feedRepository: FeedRepositoryStub()),
            authUseCase: FeedChatAuthUseCaseMock(),
            output: { _ in }
        )
    }

    func makeRecords(ids: [Int]) -> [FeedRecordDetail] {
        ids.map(makeRecord(id:))
    }

    func makeRecord(id: Int) -> FeedRecordDetail {
        FeedRecordDetail(
            recordId: id,
            recordType: .meal,
            nickname: "user\(id)",
            profileImageUrl: nil,
            recordedTime: "13:00",
            menu: "계란",
            exerciseDurationMinutes: 0,
            exerciseName: "",
            imageUrl: "https://example.com/\(id).jpg",
            imageCropRegion: nil,
            isMine: false
        )
    }

    func makeFeedRecord(id: Int, memberId: Int) -> FeedRecord {
        FeedRecord(
            recordId: id,
            recordType: .meal,
            memberId: memberId,
            nickname: "user\(id)",
            profileImageUrl: nil,
            recordedTime: "13:00",
            menu: "계란",
            exerciseDurationMinutes: 0,
            exerciseName: "",
            imageUrl: "https://example.com/\(id).jpg",
            imageCropRegion: nil,
            recordingStreakDays: 1
        )
    }

    func makeComment(id: Int) -> FeedComment {
        FeedComment(
            commentId: id,
            nickname: "user\(id)",
            profileImageUrl: nil,
            content: "댓글",
            createdTime: "13:00"
        )
    }
}

private struct FeedChatRepositoryMock: FeedChatRepositoryProtocol {
    var recordDetailPages: [Int?: FeedRecordPage] = [:]

    func getRecordDetail(
        groupId: Int,
        recordId: Int,
        cursor: Int?,
        size: Int
    ) async throws -> FeedRecordPage {
        guard let page = recordDetailPages[cursor] else { throw URLError(.unsupportedURL) }
        return page
    }

    func getComments(
        groupId: Int,
        recordId: Int,
        cursor: Int?,
        size: Int
    ) async throws -> FeedCommentPage {
        FeedCommentPage(comments: [], nextCursor: nil, hasNext: false)
    }

    func postComment(groupId: Int, recordId: Int, content: String) async throws {}
    func deleteComment(groupId: Int, recordId: Int, commentId: Int) async throws {}
    func reportComment(groupId: Int, recordId: Int, commentId: Int) async throws {}
}

private struct FeedRepositoryStub: FeedRepositoryProtocol {
    var pages: [Int?: FeedRecordPage] = [:]


    func getActivityCalendar(groupId: Int, baseDate: String) async throws -> FeedActivityCalendarModel {
        throw URLError(.unsupportedURL)
    }

    func getRecords(groupId: Int, date: String, cursor: Int?, size: Int) async throws -> FeedRecordPage {
        guard let page = pages[cursor] else { throw URLError(.unsupportedURL) }
        return page
    }

    func postRecord(_ request: FeedRecordCreateRequest) async throws {}
    func postRecordReport(groupId: Int, recordId: Int) async throws {}
    func deleteRecord(recordId: Int) async throws {}
}

@MainActor
private final class FeedChatRouterMock: FeedChatRouter {
    func route(from route: FeedChatRoute) {}
}

private struct FeedChatAuthUseCaseMock: AuthUseCaseProtocol {
    func signIn(
        loginType: SocialLoginType,
        accessToken: String
    ) async throws -> AuthSession {
        throw CancellationError()
    }

    func getUserInfo(needUpdateKeyChain: Bool) async throws -> UserInfo {
        UserInfo(
            memberId: 1,
            nickname: "테스터",
            profileImageUrl: nil,
            daysTogether: 1,
            personalInfoCompleted: true,
            groupOnboardingCompleted: true,
            mainAccessible: true
        )
    }

    func logout() async throws {}

    func deleteAccount() async throws {}
    func getSocialLoginType() -> SocialLoginType? { nil }
}
