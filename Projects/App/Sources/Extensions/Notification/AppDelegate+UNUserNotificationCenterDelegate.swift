//
//  AppDelegate+UNUserNotificationCenterDelegate.swift
//  Mody
//
//  Created by 김동준 on 7/18/26.
//

import CoreNotificationInterface
import ModyLogger
import UserNotifications

extension AppDelegate: UNUserNotificationCenterDelegate {
    /// 서버가 푸시 data에 이동 경로를 담아 보내는 키입니다.
    private static let notificationLinkKey = "link"

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    @MainActor
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let userInfo = response.notification.request.content.userInfo
        guard let rawLink = userInfo[Self.notificationLinkKey] as? String else {
            ModyLogger.debug("[Push] link not found in userInfo keys: \(userInfo.keys)")
            return
        }
        guard let link = NotificationLink(rawValue: rawLink) else {
            ModyLogger.debug("[Push] unsupported link: \(rawLink)")
            return
        }

        routeNotificationLink(link)
    }
}
