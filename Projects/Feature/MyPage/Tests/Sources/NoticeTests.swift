//
//  NoticeTests.swift
//  MyPageTests
//
//  Created by Jaewift on 12/13/26.
//

import Foundation
import XCTest
@testable import MyPage

final class NoticeTests: XCTestCase {
    func testNoticeListEndpointRequestsCursorPage() {
        let endpoint = MyPageEndpoint.getNotices(cursor: 30, size: 20)

        XCTAssertEqual(endpoint.path, "api/v1/notices")
        XCTAssertEqual(endpoint.method, .GET)
        XCTAssertEqual(endpoint.queryParameters["cursor"], "30")
        XCTAssertEqual(endpoint.queryParameters["size"], "20")
    }

    func testFirstNoticePageOmitsCursor() {
        let endpoint = MyPageEndpoint.getNotices(cursor: nil, size: 20)

        XCTAssertNil(endpoint.queryParameters["cursor"])
    }

    func testNoticeDetailEndpointRequestsNoticePath() {
        let endpoint = MyPageEndpoint.getNoticeDetail(noticeId: 7)

        XCTAssertEqual(endpoint.path, "api/v1/notices/7")
        XCTAssertEqual(endpoint.method, .GET)
    }

    func testNoticeListResponseMapsNoticesAndSkipsItemsWithoutId() throws {
        let data = Data("""
        {
          "notices": [
            { "noticeId": 1, "title": "서비스 이용약관 개정 안내", "publishedAt": "2026-11-20T10:00:00" },
            { "title": "id 없음", "publishedAt": "2026-11-19T10:00:00" }
          ],
          "nextCursor": 1,
          "hasNext": true
        }
        """.utf8)

        let page = try JSONDecoder().decode(NoticeListResponse.self, from: data).toDomain()

        XCTAssertEqual(page.notices, [
            NoticeSummary(noticeId: 1, title: "서비스 이용약관 개정 안내", publishedDate: "2026.11.20")
        ])
        XCTAssertEqual(page.nextCursor, 1)
        XCTAssertTrue(page.hasNext)
    }

    func testNoticeDetailResponseMapsContent() throws {
        let data = Data("""
        {
          "noticeId": 1,
          "title": "서비스 이용약관 개정 안내",
          "content": "안녕하세요, 모디 팀입니다.\\n모디팀 드림",
          "publishedAt": "2026-11-20T10:00:00.123456"
        }
        """.utf8)

        let notice = try XCTUnwrap(
            try JSONDecoder().decode(NoticeDetailResponse.self, from: data).toDomain()
        )

        XCTAssertEqual(notice.title, "서비스 이용약관 개정 안내")
        XCTAssertEqual(notice.content, "안녕하세요, 모디 팀입니다.\n모디팀 드림")
        XCTAssertEqual(notice.publishedDate, "2026.11.20")
    }

    func testNoticeDateTextKeepsOriginalWhenFormatIsUnknown() {
        XCTAssertEqual(NoticeDateFormatter.displayText(from: "2026-11-20T10:00:00Z"), "2026.11.20")
        XCTAssertEqual(NoticeDateFormatter.displayText(from: "곧 공개"), "곧 공개")
        XCTAssertEqual(NoticeDateFormatter.displayText(from: nil), "")
    }
}
