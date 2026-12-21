//
//  GroupOrderUpdateRequest.swift
//  ModyGroup
//
//  Created by Jaewift on 12/21/26.
//

/// 가입한 모든 그룹 ID를 화면에 보여줄 순서대로 담습니다.
struct GroupOrderUpdateRequest: Encodable, Equatable {
    let groupIds: [Int]
}
