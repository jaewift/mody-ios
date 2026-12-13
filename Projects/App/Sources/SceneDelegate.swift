//
//  SceneDelegate.swift
//  Mody
//
//  Created by 김동준 on 6/23/26.
//

import UIKit
import KakaoSDKAuth
import ModyGroupInterface

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private var appDependencyContainer: AppDependencyContainer?
    private(set) var appCoordinator: AppCoordinator?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }

        let appDependencyContainer = appDelegate.appDependencyContainer
        let appCoordinator = appDependencyContainer.makeAppCoordinator(window: window)

        self.window = window
        self.appDependencyContainer = appDependencyContainer
        self.appCoordinator = appCoordinator

        appCoordinator.start()
        // 초대 링크로 앱이 처음 실행된 경우입니다.
        handleOpenedURLs(connectionOptions.urlContexts.map(\.url))
        if let pendingLink = appDelegate.consumePendingNotificationLink() {
            appCoordinator.handle(notificationLink: pendingLink)
        }
        window.makeKeyAndVisible()
        window.addKeyboardDismissTapGestureRecognizer()
    }
    
    func scene(
        _ scene: UIScene,
        openURLContexts URLContexts: Set<UIOpenURLContext>
    ) {
        handleOpenedURLs(URLContexts.map(\.url))
    }
}

private extension SceneDelegate {
    func handleOpenedURLs(_ urls: [URL]) {
        for url in urls {
            if AuthApi.isKakaoTalkLoginUrl(url) {
                _ = AuthController.handleOpenUrl(url: url)
            } else if let inviteCode = GroupInviteLink.inviteCode(from: url) {
                appCoordinator?.handle(inviteCode: inviteCode)
            }
        }
    }
}
