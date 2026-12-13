//
//  NotificationLinkTests.swift
//  CoreNotificationTests
//
//  Created by Jaewift on 12/6/26.
//

import CoreNotificationInterface
import XCTest

final class NotificationLinkTests: XCTestCase {
    func testParsesRecordDetailLink() {
        let link = NotificationLink(rawValue: "/groups/12/records/345")

        XCTAssertEqual(link, .recordDetail(groupId: 12, recordId: 345, date: nil))
    }

    func testParsesRecordDetailLinkWithoutLeadingSlash() {
        let link = NotificationLink(rawValue: "groups/12/records/345")

        XCTAssertEqual(link, .recordDetail(groupId: 12, recordId: 345, date: nil))
    }

    func testParsesRecordDetailLinkWithTrailingSlashAndQuery() {
        let link = NotificationLink(rawValue: "/groups/12/records/345/?from=push")

        XCTAssertEqual(link, .recordDetail(groupId: 12, recordId: 345, date: nil))
    }

    func testParsesRecordDetailLinkFromAbsoluteURL() {
        let link = NotificationLink(rawValue: "https://mody.app/groups/12/records/345")

        XCTAssertEqual(link, .recordDetail(groupId: 12, recordId: 345, date: nil))
    }

    func testParsesRecordDateFromQuery() {
        let link = NotificationLink(rawValue: "/groups/12/records/345?date=2026-12-06")

        XCTAssertEqual(link, .recordDetail(groupId: 12, recordId: 345, date: "2026-12-06"))
    }

    func testIgnoresMalformedRecordDate() {
        let link = NotificationLink(rawValue: "/groups/12/records/345?date=2026/12/06")

        XCTAssertEqual(link, .recordDetail(groupId: 12, recordId: 345, date: nil))
    }

    func testReturnsNilForLegacyCommentLinkWithoutGroupId() {
        XCTAssertNil(NotificationLink(rawValue: "/records/345"))
    }

    func testReturnsNilForNonNumericIds() {
        XCTAssertNil(NotificationLink(rawValue: "/groups/abc/records/345"))
        XCTAssertNil(NotificationLink(rawValue: "/groups/12/records/xyz"))
    }

    func testReturnsNilForNonPositiveIds() {
        XCTAssertNil(NotificationLink(rawValue: "/groups/0/records/345"))
        XCTAssertNil(NotificationLink(rawValue: "/groups/12/records/-1"))
    }

    func testReturnsNilForUnknownOrEmptyLink() {
        XCTAssertNil(NotificationLink(rawValue: ""))
        XCTAssertNil(NotificationLink(rawValue: "/challenges"))
        XCTAssertNil(NotificationLink(rawValue: "/groups/12/records/345/comments"))
    }
}
