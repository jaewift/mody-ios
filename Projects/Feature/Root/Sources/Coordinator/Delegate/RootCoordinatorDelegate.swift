//
//  RootCoordinatorDelegate.swift
//  Root
//
//  Created by 김동준 on 6/25/26
//

@MainActor
public protocol RootCoordinatorDelegate: AnyObject {
    func didFinishAuthentication(_ coordinator: RootCoordinator)
    /// 초대 링크로 받아 둔 코드를 꺼냅니다. 꺼낸 코드는 다시 쓰이지 않도록 비워집니다.
    func consumePendingInviteCode() -> String?
}
