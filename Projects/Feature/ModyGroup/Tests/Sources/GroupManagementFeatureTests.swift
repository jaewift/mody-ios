//
//  GroupManagementFeatureTests.swift
//  ModyGroupTests
//
//  Created by Jaewift on 12/21/26.
//

import ComposableArchitecture
import CommonDomain
import Foundation
import ModyGroupInterface
import XCTest
@testable import ModyGroup

@MainActor
final class GroupManagementFeatureTests: XCTestCase {
    private let groupA = GroupModel(groupId: 1, name: "아자아자", code: "AAAAAA", memberCount: 3)
    private let groupB = GroupModel(groupId: 2, name: "2키로만 빼자", code: "BBBBBB", memberCount: 2)
    private let groupC = GroupModel(groupId: 3, name: "퀸의 모임", code: "CCCCCC", memberCount: 4)

    // MARK: - 목록

    func testOnAppearLoadsGroups() async {
        let groupUseCase = GroupManagementUseCaseSpy(groups: [groupA, groupB])
        let store = makeStore(groupUseCase: groupUseCase)
        store.exhaustivity = .off

        await store.send(.onAppear)
        await store.receive(\.groupsFetched)

        XCTAssertEqual(store.state.groups, [groupA, groupB])
        XCTAssertFalse(store.state.isLoading)
    }

    func testOrderEditIsAvailableOnlyWithTwoOrMoreGroups() {
        var state = GroupManagementFeature.State()
        state.groups = [groupA]
        XCTAssertFalse(state.canEditOrder)

        state.groups = [groupA, groupB]
        XCTAssertTrue(state.canEditOrder)
    }

    // MARK: - 순서 편집

    func testMovingGroupsInEditModeChangesOnlyEditingOrder() async {
        let store = makeStore(initialGroups: [groupA, groupB, groupC])
        store.exhaustivity = .off

        await store.send(.orderEditButtonTapped)
        await store.send(.groupsMoved(from: IndexSet(integer: 1), to: 0))

        XCTAssertTrue(store.state.isEditingOrder)
        XCTAssertEqual(store.state.editingGroups, [groupB, groupA, groupC])
        XCTAssertEqual(store.state.groups, [groupA, groupB, groupC])
    }

    func testCancelOrderEditRestoresOriginalOrder() async {
        let store = makeStore(initialGroups: [groupA, groupB, groupC])
        store.exhaustivity = .off

        await store.send(.orderEditButtonTapped)
        await store.send(.groupsMoved(from: IndexSet(integer: 2), to: 0))
        await store.send(.orderEditCancelTapped)

        XCTAssertFalse(store.state.isEditingOrder)
        XCTAssertEqual(store.state.groups, [groupA, groupB, groupC])
    }

    func testDoneOrderEditAppliesNewOrderImmediatelyWithoutLoading() async {
        let store = makeStore(initialGroups: [groupA, groupB, groupC])
        store.exhaustivity = .off

        await store.send(.orderEditButtonTapped)
        await store.send(.groupsMoved(from: IndexSet(integer: 2), to: 0))
        await store.send(.orderEditDoneTapped)

        // 서버 응답을 기다리지 않고 바로 새 순서로 편집을 끝냅니다.
        XCTAssertEqual(store.state.groups, [groupC, groupA, groupB])
        XCTAssertFalse(store.state.isEditingOrder)
        XCTAssertFalse(store.state.isLoading)
        await store.finish()
    }

    func testDoneOrderEditSavesNewOrderAndNotifiesGroupUpdate() async {
        let groupUseCase = GroupManagementUseCaseSpy(groups: [])
        let outputs = OutputRecorder()
        let store = makeStore(
            initialGroups: [groupA, groupB, groupC],
            groupUseCase: groupUseCase,
            outputs: outputs
        )
        store.exhaustivity = .off

        await store.send(.orderEditButtonTapped)
        await store.send(.groupsMoved(from: IndexSet(integer: 2), to: 0))
        await store.send(.orderEditDoneTapped)
        await store.receive(\.orderSaved)
        await store.finish()

        let savedOrders = await groupUseCase.savedOrders
        XCTAssertEqual(savedOrders, [[3, 1, 2]])
        XCTAssertEqual(store.state.groups, [groupC, groupA, groupB])
        XCTAssertEqual(outputs.values, [.groupUpdated])
    }

    func testDoneOrderEditWithoutChangesSkipsSaving() async {
        let groupUseCase = GroupManagementUseCaseSpy(groups: [])
        let store = makeStore(initialGroups: [groupA, groupB], groupUseCase: groupUseCase)
        store.exhaustivity = .off

        await store.send(.orderEditButtonTapped)
        await store.send(.orderEditDoneTapped)
        await store.finish()

        let savedOrders = await groupUseCase.savedOrders
        XCTAssertTrue(savedOrders.isEmpty)
        XCTAssertFalse(store.state.isEditingOrder)
    }

    func testOrderSaveFailureRestoresPreviousOrderAndShowsError() async {
        let groupUseCase = GroupManagementUseCaseSpy(groups: [], orderError: NetworkError.unknown)
        let outputs = OutputRecorder()
        let store = makeStore(
            initialGroups: [groupA, groupB],
            groupUseCase: groupUseCase,
            outputs: outputs
        )
        store.exhaustivity = .off

        await store.send(.orderEditButtonTapped)
        await store.send(.groupsMoved(from: IndexSet(integer: 1), to: 0))
        await store.send(.orderEditDoneTapped)
        await store.receive(\.orderSaveFailed)

        XCTAssertFalse(store.state.isEditingOrder)
        XCTAssertEqual(store.state.groups, [groupA, groupB])
        XCTAssertEqual(store.state.alertCase, .error(.unknown))
        XCTAssertTrue(outputs.values.isEmpty)
    }

    func testOrderEditCannotStartWhileSavingPreviousOrder() async {
        let groupUseCase = GroupManagementUseCaseSpy(groups: [], orderDelay: .milliseconds(300))
        let store = makeStore(initialGroups: [groupA, groupB], groupUseCase: groupUseCase)
        store.exhaustivity = .off

        await store.send(.orderEditButtonTapped)
        await store.send(.groupsMoved(from: IndexSet(integer: 1), to: 0))
        await store.send(.orderEditDoneTapped)
        await store.send(.orderEditButtonTapped)

        // 저장 결과로 순서가 되돌려질 수 있으므로 저장이 끝나기 전에는 다시 편집하지 않습니다.
        XCTAssertFalse(store.state.isEditingOrder)
        await store.finish()
    }

    // MARK: - 더보기 메뉴

    func testMoreButtonOpensMenuForGroup() async {
        let store = makeStore(initialGroups: [groupA, groupB])
        store.exhaustivity = .off

        await store.send(.moreButtonTapped(groupB))

        XCTAssertEqual(store.state.menuGroup, groupB)
    }

    func testCopyCodeClosesMenuAndShowsCopiedMessage() async {
        let store = makeStore(initialGroups: [groupA])
        store.exhaustivity = .off

        await store.send(.moreButtonTapped(groupA))
        await store.send(.copyCodeTapped)

        XCTAssertNil(store.state.menuGroup)
        XCTAssertTrue(store.state.isCodeCopied)
        await store.skipInFlightEffects()
    }

    func testKakaoShareSendsSelectedGroupCodeAndName() async {
        let shareUseCase = ShareGroupInviteUseCaseSpy()
        let store = makeStore(initialGroups: [groupA, groupB], shareUseCase: shareUseCase)
        store.exhaustivity = .off

        await store.send(.moreButtonTapped(groupB))
        await store.send(.kakaoShareTapped)
        await store.receive(\.shareFinished)

        let sharedItems = await shareUseCase.sharedItems
        XCTAssertEqual(sharedItems.map(\.code), ["BBBBBB"])
        XCTAssertEqual(sharedItems.map(\.groupName), ["2키로만 빼자"])
        XCTAssertNil(store.state.menuGroup)
        XCTAssertFalse(store.state.isLoading)
    }

    func testExitMenuAsksConfirmationBeforeLeaving() async {
        let store = makeStore(initialGroups: [groupA, groupB])
        store.exhaustivity = .off

        await store.send(.moreButtonTapped(groupB))
        await store.send(.exitGroupTapped)

        XCTAssertNil(store.state.menuGroup)
        XCTAssertEqual(store.state.alertCase, .exitConfirmation(groupID: 2))
    }

    func testConfirmExitRemovesGroupAndNotifiesGroupUpdate() async {
        let groupUseCase = GroupManagementUseCaseSpy(groups: [])
        let outputs = OutputRecorder()
        let store = makeStore(
            initialGroups: [groupA, groupB],
            groupUseCase: groupUseCase,
            outputs: outputs
        )
        store.exhaustivity = .off

        await store.send(.moreButtonTapped(groupB))
        await store.send(.exitGroupTapped)
        await store.send(.exitConfirmationTapped)
        await store.receive(\.groupExited)
        await store.finish()

        let exitedGroupIDs = await groupUseCase.exitedGroupIDs
        XCTAssertEqual(exitedGroupIDs, [2])
        XCTAssertEqual(store.state.groups, [groupA])
        XCTAssertEqual(outputs.values, [.groupUpdated])
    }

    func testExitingLastGroupRoutesToGroupParticipate() async {
        let routes = RouteRecorder()
        let store = makeStore(initialGroups: [groupA], routes: routes)
        store.exhaustivity = .off

        await store.send(.moreButtonTapped(groupA))
        await store.send(.exitGroupTapped)
        await store.send(.exitConfirmationTapped)
        await store.receive(\.groupExited)
        await store.finish()

        XCTAssertTrue(store.state.groups.isEmpty)
        XCTAssertEqual(routes.values, [.routeToGroupParticipate])
    }
}

private extension GroupManagementFeatureTests {
    func makeStore(
        initialGroups: [GroupModel] = [],
        groupUseCase: GroupManagementUseCaseSpy = GroupManagementUseCaseSpy(groups: []),
        shareUseCase: ShareGroupInviteUseCaseSpy = ShareGroupInviteUseCaseSpy(),
        outputs: OutputRecorder? = nil,
        routes: RouteRecorder? = nil
    ) -> TestStoreOf<GroupManagementFeature> {
        let outputs = outputs ?? OutputRecorder()
        let routes = routes ?? RouteRecorder()
        var state = GroupManagementFeature.State()
        state.groups = initialGroups

        return TestStore(initialState: state) {
            GroupManagementFeature(
                groupUseCase: groupUseCase,
                shareGroupInviteUseCase: shareUseCase,
                router: { routes.values.append($0) },
                output: { outputs.values.append($0) }
            )
        }
    }
}

@MainActor
private final class OutputRecorder {
    var values: [ModyGroupOutput] = []
}

@MainActor
private final class RouteRecorder {
    var values: [GroupManagementRoute] = []
}

private actor GroupManagementUseCaseSpy: GroupUseCaseProtocol {
    private let groups: [GroupModel]
    private let orderError: Error?
    private let orderDelay: Duration?
    private(set) var savedOrders: [[Int]] = []
    private(set) var exitedGroupIDs: [Int] = []

    init(groups: [GroupModel], orderError: Error? = nil, orderDelay: Duration? = nil) {
        self.groups = groups
        self.orderError = orderError
        self.orderDelay = orderDelay
    }

    func createGroup(name: String) async throws -> String { "" }
    func joinGroup(code: String) async throws {}
    func getGroups() async throws -> [GroupModel] { groups }
    func exitGroup(groupId: Int) async throws { exitedGroupIDs.append(groupId) }

    func updateGroupOrder(groupIds: [Int]) async throws {
        if let orderDelay { try await Task.sleep(for: orderDelay) }
        if let orderError { throw orderError }
        savedOrders.append(groupIds)
    }
}

private actor ShareGroupInviteUseCaseSpy: ShareGroupInviteUseCaseProtocol {
    struct SharedItem: Equatable {
        let code: String
        let groupName: String
    }

    private(set) var sharedItems: [SharedItem] = []

    func shareCodeToKakao(code: String, groupName: String) async throws {
        sharedItems.append(SharedItem(code: code, groupName: groupName))
    }
}
