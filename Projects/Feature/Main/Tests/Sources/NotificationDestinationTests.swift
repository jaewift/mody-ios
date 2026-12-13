//
//  NotificationDestinationTests.swift
//  MainTests
//
//  Created by Jaewift on 12/6/26.
//

import CoreNotificationInterface
import XCTest
@testable import Main

final class NotificationDestinationTests: XCTestCase {
    func testCommentNotificationWithGroupLinkRoutesToRecordDetail() {
        let item = makeItem(type: .commentCreated, link: "/groups/3/records/42")

        XCTAssertEqual(
            NotificationFeature.destination(for: item),
            .recordDetail(groupId: 3, recordId: 42, date: nil)
        )
    }

    func testCommentNotificationPassesRecordDateFromLink() {
        let item = makeItem(type: .commentCreated, link: "/groups/3/records/42?date=2026-12-06")

        XCTAssertEqual(
            NotificationFeature.destination(for: item),
            .recordDetail(groupId: 3, recordId: 42, date: "2026-12-06")
        )
    }

    func testLegacyCommentNotificationWithoutGroupIdDoesNotRoute() {
        let item = makeItem(type: .commentCreated, link: "/records/42")

        XCTAssertNil(NotificationFeature.destination(for: item))
    }

    func testBuddyRecordNotificationsRouteToRecordDetail() {
        let meal = makeItem(type: .buddyMealRecorded, link: "/groups/3/records/42")
        let exercise = makeItem(type: .buddyExerciseRecorded, link: "/groups/3/records/43")

        XCTAssertEqual(
            NotificationFeature.destination(for: meal),
            .recordDetail(groupId: 3, recordId: 42, date: nil)
        )
        XCTAssertEqual(
            NotificationFeature.destination(for: exercise),
            .recordDetail(groupId: 3, recordId: 43, date: nil)
        )
    }

    func testBuddyRecordNotificationWithoutValidLinkFallsBackToFeed() {
        let item = makeItem(type: .buddyMealRecorded, link: "")

        XCTAssertEqual(NotificationFeature.destination(for: item), .feed)
    }

    func testExistingNotificationTypesKeepTheirRoutes() {
        XCTAssertEqual(NotificationFeature.destination(for: makeItem(type: .mealReminder)), .record(.meal))
        XCTAssertEqual(NotificationFeature.destination(for: makeItem(type: .exerciseReminder)), .record(.exercise))
        XCTAssertEqual(NotificationFeature.destination(for: makeItem(type: .buddyNudge)), .feed)
        XCTAssertEqual(NotificationFeature.destination(for: makeItem(type: .weeklyChallengeCompleted)), .challenge)
    }
}

private extension NotificationDestinationTests {
    func makeItem(type: NotificationType, link: String = "") -> NotificationItem {
        NotificationItem(
            notificationId: 1,
            type: type,
            title: "제목",
            description: "내용",
            link: link,
            createdAt: "2026-12-06T10:00:00",
            isRead: false
        )
    }
}
