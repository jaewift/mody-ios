//
//  GroupManagementRoute.swift
//  ModyGroupInterface
//
//  Created by Jaewift on 12/21/26.
//

public enum GroupManagementRoute: Equatable {
    case back
    /// 마지막 그룹에서 나가 참여한 그룹이 없을 때 그룹 참여 화면으로 이동합니다.
    case routeToGroupParticipate
}

@MainActor
public protocol GroupManagementRouter: AnyObject {
    func route(from route: GroupManagementRoute)
}
