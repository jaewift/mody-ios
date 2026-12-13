//
//  AppCoordinator+.swift
//  Mody
//
//  Created by 김동준 on 6/25/26
//

import Root
import UIKit

extension AppCoordinator {
    @MainActor
    func showRoot(animated: Bool) {
        mainCoordinator = nil

        let coordinator = makeRootCoordinator(self)
        rootCoordinator = coordinator
        setRoot(coordinator.navigationController, animated: animated)
        coordinator.start()
    }

    @MainActor
    func showSignIn(animated: Bool) {
        mainCoordinator = nil
        // 로그아웃 등으로 로그인 화면에 오면 이전 계정 알림으로 이동하지 않도록 버립니다.
        pendingNotificationLink = nil

        let coordinator = makeRootCoordinator(self)
        rootCoordinator = coordinator
        setRoot(coordinator.navigationController, animated: animated)
        coordinator.startSignIn()
    }
    
    @MainActor
    func showMain(animated: Bool) {
        rootCoordinator = nil

        let coordinator = mainBuilder.makeMainCoordinator(delegate: self)
        mainCoordinator = coordinator
        setRoot(coordinator.navigationController, animated: animated)
        coordinator.start()
        routePendingNotificationLink()
        routePendingInviteCode()
    }

    @MainActor
    func setRoot(_ viewController: UIViewController, animated: Bool) {
        guard animated else {
            window.rootViewController = viewController
            return
        }

        UIView.transition(
            with: window,
            duration: 0.25,
            options: [.transitionCrossDissolve, .allowAnimatedContent],
            animations: { [weak window] in
                window?.rootViewController = viewController
            }
        )
    }
}
