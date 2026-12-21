//
//  GroupManagementFeature.swift
//  ModyGroup
//
//  Created by Jaewift on 12/21/26.
//

import Base
import CommonDomain
import ComposableArchitecture
import Foundation
import ModyGroupInterface

@Reducer
public struct GroupManagementFeature {
    private static let copyMessageDuration: Duration = .seconds(2)

    private let groupUseCase: GroupUseCaseProtocol
    private let shareGroupInviteUseCase: ShareGroupInviteUseCaseProtocol
    private let router: @MainActor (GroupManagementRoute) -> Void
    private let output: @MainActor (ModyGroupOutput) -> Void

    public init(
        groupUseCase: GroupUseCaseProtocol,
        shareGroupInviteUseCase: ShareGroupInviteUseCaseProtocol,
        router: @escaping @MainActor (GroupManagementRoute) -> Void,
        output: @escaping @MainActor (ModyGroupOutput) -> Void
    ) {
        self.groupUseCase = groupUseCase
        self.shareGroupInviteUseCase = shareGroupInviteUseCase
        self.router = router
        self.output = output
    }

    @ObservableState
    public struct State: Equatable {
        enum AlertCase: Equatable {
            case exitConfirmation(groupID: Int)
            case error(NetworkError)
        }

        enum CancelID: Hashable {
            case copyMessage
        }

        var groups: [GroupModel] = []
        /// 순서 편집 중일 때만 값이 있고, 완료 전까지는 `groups`를 바꾸지 않습니다.
        var editingGroups: [GroupModel]?
        /// 더보기 메뉴 바텀시트를 띄운 그룹입니다.
        var menuGroup: GroupModel?
        var alertCase: AlertCase?
        var alertState = AlertFeature.State(dismissOnScrimTap: false)
        var isLoading = false
        /// 순서 저장 요청이 끝나기 전에는 다시 편집하지 않도록 막습니다.
        var isSavingOrder = false
        var isCodeCopied = false

        public init() {}

        var isEditingOrder: Bool {
            editingGroups != nil
        }

        var canEditOrder: Bool {
            groups.count > 1
        }
    }

    public enum Action {
        case alertAction(AlertFeature.Action)
        case onAppear
        case backButtonTapped
        case groupsFetched([GroupModel])
        case groupsFetchFailed(NetworkError)

        case orderEditButtonTapped
        case orderEditCancelTapped
        case orderEditDoneTapped
        case groupsMoved(from: IndexSet, to: Int)
        case orderSaved
        case orderSaveFailed(NetworkError, previousGroups: [GroupModel])

        case moreButtonTapped(GroupModel)
        case menuDismissed
        case copyCodeTapped
        case copyMessageExpired
        case kakaoShareTapped
        case shareFinished
        case exitGroupTapped
        case exitConfirmationTapped
        case groupExited(groupID: Int)
        case groupExitFailed(NetworkError)
    }

    public var body: some ReducerOf<Self> {
        Scope(state: \.alertState, action: \.alertAction) {
            AlertFeature()
        }

        Reduce { state, action in
            switch action {
            case .alertAction(.dismiss):
                state.alertCase = nil
                return .none
            case .alertAction:
                return .none
            case .onAppear:
                state.isLoading = true
                return .run { send in
                    await send(fetchGroups())
                }
            case .backButtonTapped:
                return .run { [router] _ in
                    await router(.back)
                }
            case let .groupsFetched(groups):
                state.groups = groups
                state.isLoading = false
                return .none
            case let .groupsFetchFailed(error),
                 let .groupExitFailed(error):
                state.isLoading = false
                return showError(error, state: &state)

            case .orderEditButtonTapped,
                 .orderEditCancelTapped,
                 .orderEditDoneTapped,
                 .groupsMoved,
                 .orderSaved,
                 .orderSaveFailed:
                return reduceOrderEdit(state: &state, action: action)

            case .moreButtonTapped,
                 .menuDismissed,
                 .copyCodeTapped,
                 .copyMessageExpired,
                 .kakaoShareTapped,
                 .shareFinished,
                 .exitGroupTapped,
                 .exitConfirmationTapped,
                 .groupExited:
                return reduceMenu(state: &state, action: action)
            }
        }
    }
}

// MARK: - 순서 편집

private extension GroupManagementFeature {
    func reduceOrderEdit(state: inout State, action: Action) -> Effect<Action> {
        switch action {
        case .orderEditButtonTapped:
            guard state.canEditOrder, !state.isSavingOrder else { return .none }
            state.editingGroups = state.groups
            return .none
        case .orderEditCancelTapped:
            state.editingGroups = nil
            return .none
        case let .groupsMoved(source, destination):
            state.editingGroups?.move(fromOffsets: source, toOffset: destination)
            return .none
        case .orderEditDoneTapped:
            guard let editingGroups = state.editingGroups else { return .none }

            let previousGroups = state.groups
            state.editingGroups = nil
            guard editingGroups != previousGroups else { return .none }

            // 서버 응답을 기다리지 않고 바로 반영하고, 실패하면 이전 순서로 되돌립니다.
            state.groups = editingGroups
            state.isSavingOrder = true
            return .run { send in
                await send(saveOrder(editingGroups, previousGroups: previousGroups))
            }
        case .orderSaved:
            state.isSavingOrder = false
            return .run { [output] _ in
                await output(.groupUpdated)
            }
        case let .orderSaveFailed(error, previousGroups):
            state.isSavingOrder = false
            state.groups = previousGroups
            return showError(error, state: &state)
        default:
            return .none
        }
    }

    func saveOrder(_ groups: [GroupModel], previousGroups: [GroupModel]) async -> Action {
        do {
            try await groupUseCase.updateGroupOrder(groupIds: groups.map(\.groupId))
            return .orderSaved
        } catch {
            return .orderSaveFailed(
                error as? NetworkError ?? .unknown,
                previousGroups: previousGroups
            )
        }
    }
}

// MARK: - 더보기 메뉴

private extension GroupManagementFeature {
    func reduceMenu(state: inout State, action: Action) -> Effect<Action> {
        switch action {
        case let .moreButtonTapped(group):
            state.menuGroup = group
            return .none
        case .menuDismissed:
            state.menuGroup = nil
            return .none
        case .copyCodeTapped:
            state.menuGroup = nil
            state.isCodeCopied = true
            return .run { send in
                try await Task.sleep(for: Self.copyMessageDuration)
                await send(.copyMessageExpired)
            }
            .cancellable(id: State.CancelID.copyMessage, cancelInFlight: true)
        case .copyMessageExpired:
            state.isCodeCopied = false
            return .none
        case .kakaoShareTapped:
            guard !state.isLoading, let group = state.menuGroup else { return .none }
            state.menuGroup = nil
            state.isLoading = true
            return .run { send in
                // 그룹 초대 화면과 같이, 공유에 실패해도 로딩만 해제합니다.
                try? await shareGroupInviteUseCase.shareCodeToKakao(
                    code: group.code,
                    groupName: group.name
                )
                await send(.shareFinished)
            }
        case .shareFinished:
            state.isLoading = false
            return .none
        case .exitGroupTapped:
            guard let group = state.menuGroup else { return .none }
            state.menuGroup = nil
            state.alertCase = .exitConfirmation(groupID: group.groupId)
            return .send(.alertAction(.present))
        case .exitConfirmationTapped:
            guard case let .exitConfirmation(groupID) = state.alertCase else { return .none }
            state.isLoading = true
            return .merge(
                .send(.alertAction(.dismiss)),
                .run { send in
                    await send(exitGroup(groupID: groupID))
                }
            )
        case let .groupExited(groupID):
            state.groups.removeAll { $0.groupId == groupID }
            state.isLoading = false
            let hasNoGroup = state.groups.isEmpty

            return .run { [output, router] _ in
                await output(.groupUpdated)
                if hasNoGroup {
                    await router(.routeToGroupParticipate)
                }
            }
        default:
            return .none
        }
    }

    func exitGroup(groupID: Int) async -> Action {
        do {
            try await groupUseCase.exitGroup(groupId: groupID)
            return .groupExited(groupID: groupID)
        } catch {
            return .groupExitFailed(error as? NetworkError ?? .unknown)
        }
    }
}

// MARK: - 공통

private extension GroupManagementFeature {
    func fetchGroups() async -> Action {
        do {
            let groups = try await groupUseCase.getGroups()
            return .groupsFetched(groups)
        } catch {
            return .groupsFetchFailed(error as? NetworkError ?? .unknown)
        }
    }

    func showError(_ error: NetworkError, state: inout State) -> Effect<Action> {
        state.alertCase = .error(error)
        return .send(.alertAction(.present))
    }
}
