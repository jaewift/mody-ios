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
    /// 메인 화면이 뜨기 전에 초대 링크로 받은 그룹 초대 코드입니다.
    /// 가입 후 그룹 참여 단계나 메인 진입 시 한 번만 쓰입니다.
    var pendingInviteCode: String?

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

    /// 메인 화면이 떠 있으면 바로 참여 화면을 열고, 아니면 코드를 보관합니다.
    @MainActor
    func handle(inviteCode: String) {
        guard let mainCoordinator else {
            pendingInviteCode = inviteCode
            return
        }
        mainCoordinator.showGroupParticipate(inviteCode: inviteCode)
    }

    @MainActor
    func routePendingInviteCode() {
        guard let mainCoordinator, let inviteCode = pendingInviteCode else { return }
        pendingInviteCode = nil
        mainCoordinator.showGroupParticipate(inviteCode: inviteCode)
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
