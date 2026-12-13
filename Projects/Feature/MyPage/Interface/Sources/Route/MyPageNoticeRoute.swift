//
//  MyPageNoticeRoute.swift
//  MyPageInterface
//
//  Created by Jaewift on 12/13/26.
//

public enum MyPageNoticeRoute: Equatable {
    case back
    case routeToNoticeDetail(noticeId: Int)
}

@MainActor
public protocol MyPageNoticeRouter: AnyObject {
    func route(from route: MyPageNoticeRoute)
}
