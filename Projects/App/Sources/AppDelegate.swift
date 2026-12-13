//
//  AppDelegate.swift
//  Mody
//
//  Created by 김동준 on 6/23/26.

import UIKit
import CoreModyImageInterface
import CoreNotificationInterface
import DesignSystem
import FirebaseCore
import FirebaseMessaging
import KakaoSDKCommon
import ModyLogger

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    let appDependencyContainer = AppDependencyContainer()
    lazy var notificationUseCase = appDependencyContainer.makeNotificationUseCase()
    lazy var temporaryImageFileUseCase = appDependencyContainer.makeTemporaryImageFileUseCase()
    /// 화면(AppCoordinator)이 준비되기 전에 눌린 푸시의 이동 경로입니다.
    private var pendingNotificationLink: NotificationLink?

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
    
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        appDependencyContainer.initializeAnalytics()
        DesignSystemFontFamily.registerAllCustomFonts()
        appDependencyContainer.configureFirebaseAnalyticsCollection()
        FirebaseApp.configure()
        configureNotifications(application)
        configureKakaoSDK()
        do {
            try temporaryImageFileUseCase.removeExpiredImages(olderThan: 24 * 60 * 60)
        } catch {
            ModyLogger.error("[TemporaryImage] cleanup failed: \(error)")
        }
        return true
    }
}

extension AppDelegate {
    /// 푸시로 받은 경로로 이동합니다. 화면이 아직 없으면 보관했다가 Scene이 붙을 때 넘깁니다.
    @MainActor
    func routeNotificationLink(_ link: NotificationLink) {
        guard let appCoordinator = activeAppCoordinator else {
            pendingNotificationLink = link
            return
        }
        appCoordinator.handle(notificationLink: link)
    }

    @MainActor
    func consumePendingNotificationLink() -> NotificationLink? {
        defer { pendingNotificationLink = nil }
        return pendingNotificationLink
    }

    @MainActor
    private var activeAppCoordinator: AppCoordinator? {
        UIApplication.shared.connectedScenes
            .compactMap { ($0.delegate as? SceneDelegate)?.appCoordinator }
            .first
    }
}

private extension AppDelegate {
    func configureKakaoSDK() {
        guard let appKey = Bundle.main.object(forInfoDictionaryKey: "KAKAO_NATIVE_APP_KEY") as? String else {
            return
        }

        KakaoSDK.initSDK(appKey: appKey)
    }

    func configureNotifications(_ application: UIApplication) {
        UNUserNotificationCenter.current().delegate = self

        let messaging = Messaging.messaging()
        messaging.delegate = self
        messaging.isAutoInitEnabled = true

        ModyLogger.debug("[FCM] auto init:, \(messaging.isAutoInitEnabled)")
        application.registerForRemoteNotifications()
    }
}
