//
//  NotificationLink.swift
//  CoreNotificationInterface
//
//  Created by Jaewift on 12/6/26.
//

import Foundation

/// 서버가 알림(푸시 data, 알림 목록)의 `link`로 내려주는 이동 경로입니다.
public enum NotificationLink: Equatable {
    /// `/groups/{groupId}/records/{recordId}?date=yyyy-MM-dd` 형식의 기록 상세(댓글) 화면입니다.
    /// `date`는 기록을 올린 날로, 없거나 형식이 맞지 않으면 nil입니다.
    case recordDetail(groupId: Int, recordId: Int, date: String?)

    private enum PathComponent {
        static let groups = "groups"
        static let records = "records"
    }

    private enum QueryName {
        static let date = "date"
    }

    /// 날짜별 피드 조회의 `date`와 같은 yyyy-MM-dd 형식입니다.
    private static let datePattern = #"^\d{4}-\d{2}-\d{2}$"#

    /// 앱이 이동할 수 없는 경로라면 nil을 돌려줍니다.
    /// groupId가 없는 예전 댓글 알림 링크(`/records/{recordId}`)도 여기에 해당합니다.
    public init?(rawValue: String) {
        let urlComponents = URLComponents(string: rawValue)
        let path = urlComponents?.path ?? rawValue
        let components = path.split(separator: "/").map(String.init)

        guard components.count == 4,
              components[0] == PathComponent.groups,
              components[2] == PathComponent.records,
              let groupId = Self.positiveInt(components[1]),
              let recordId = Self.positiveInt(components[3]) else {
            return nil
        }

        let date = urlComponents?.queryItems?
            .first { $0.name == QueryName.date }?
            .value
            .flatMap(Self.validDate)

        self = .recordDetail(groupId: groupId, recordId: recordId, date: date)
    }

    private static func validDate(_ value: String) -> String? {
        value.range(of: datePattern, options: .regularExpression) == nil ? nil : value
    }

    private static func positiveInt(_ value: String) -> Int? {
        guard let number = Int(value), number > 0 else { return nil }
        return number
    }
}
