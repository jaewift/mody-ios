//
//  MainInterface.swift
//  MainInterface
//
//  Created by 김동준 on 7/24/26.
//

import UIKit

public protocol MainBuildable {
    @MainActor
    func makeMainCoordinator(delegate: MainCoordinatorDelegate) -> MainCoordinating
}

public protocol MainCoordinating: AnyObject {
    var navigationController: UINavigationController { get }

    @MainActor
    func start()

    /// 알림(푸시)으로 받은 기록의 상세(댓글) 화면을 띄웁니다.
    /// - Parameter date: 기록을 올린 날(yyyy-MM-dd)입니다. 모르면 nil이며, 이때는 기록 상세 조회로 대신합니다.
    @MainActor
    func showRecordDetail(groupId: Int, recordId: Int, date: String?)

    /// 초대 링크로 받은 코드가 채워진 그룹 참여 화면을 띄웁니다.
    @MainActor
    func showGroupParticipate(inviteCode: String)
}
