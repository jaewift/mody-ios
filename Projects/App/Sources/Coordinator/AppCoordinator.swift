//
//  AppCoordinator.swift
//  Mody
//
//  Created by 김동준 on 6/25/26
//

import CoreNotificationInterface
import UIKit
import Root
import MainInterface

final class AppCoordinator {
    let window: UIWindow
    let makeRootCoordinator: (RootCoordinatorDelegate) -> RootCoordinator
    let mainBuilder: MainBuildable

    var rootCoordinator: RootCoordinator?
    var mainCoordinator: MainCoordinating?
    /// 메인 화면이 뜨기 전(스플래시·로그인 중)에 받은 알림 이동 경로입니다.
    var pendingNotificationLink: NotificationLink?

    init(
        window: UIWindow,
        makeRootCoordinator: @escaping (RootCoordinatorDelegate) -> RootCoordinator,
        mainBuilder: MainBuildable
    ) {
        self.window = window
        self.makeRootCoordinator = makeRootCoordinator
        self.mainBuilder = mainBuilder
    }

    @MainActor
    func start() {
        showRoot(animated: false)
    }

    /// 메인 화면이 떠 있으면 바로 이동하고, 아니면 메인이 뜬 뒤에 이동합니다.
    @MainActor
    func handle(notificationLink: NotificationLink) {
        guard let mainCoordinator else {
            pendingNotificationLink = notificationLink
            return
        }
        route(notificationLink, with: mainCoordinator)
    }

    @MainActor
    func routePendingNotificationLink() {
        guard let mainCoordinator, let link = pendingNotificationLink else { return }
        pendingNotificationLink = nil
        route(link, with: mainCoordinator)
    }

    @MainActor
    private func route(_ link: NotificationLink, with mainCoordinator: MainCoordinating) {
        switch link {
        case let .recordDetail(groupId, recordId, date):
            mainCoordinator.showRecordDetail(groupId: groupId, recordId: recordId, date: date)
        }
    }
}
