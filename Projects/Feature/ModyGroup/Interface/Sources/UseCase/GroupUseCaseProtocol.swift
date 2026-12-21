//
//  GroupUseCaseProtocol.swift
//  ModyGroupInterface
//
//  Created by 김동준 on 7/13/26.
//

import CommonDomain

public protocol GroupUseCaseProtocol {
    func createGroup(name: String) async throws -> String
    func joinGroup(code: String) async throws
    func getGroups() async throws -> [GroupModel]
    func exitGroup(groupId: Int) async throws
    /// 가입한 모든 그룹 ID를 표시할 순서대로 보내 저장합니다.
    func updateGroupOrder(groupIds: [Int]) async throws
}
