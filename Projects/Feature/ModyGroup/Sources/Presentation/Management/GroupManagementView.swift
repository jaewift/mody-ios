//
//  GroupManagementView.swift
//  ModyGroup
//
//  Created by Jaewift on 12/21/26.
//

import Base
import CommonDomain
import ComposableArchitecture
import DesignSystem
import SwiftUI

public struct GroupManagementView: View {
    @Bindable private var store: StoreOf<GroupManagementFeature>

    public init(store: StoreOf<GroupManagementFeature>) {
        self.store = store
    }

    public var body: some View {
        VStack(spacing: 0) {
            if store.isEditingOrder {
                orderEditNavigationBar
                orderEditList
            } else {
                navigationBar
                groupList
            }
        }
        .background(Color.systemWhite)
        .overlay(alignment: .bottom) {
            if store.isCodeCopied {
                copiedMessage
            }
        }
        .animation(.easeInOut(duration: 0.2), value: store.isCodeCopied)
        .onAppear { store.send(.onAppear) }
        .sheet(item: menuItem) { item in
            GroupManagementMenuSheet(
                group: item.group,
                onCopyCodeTap: {
                    UIPasteboard.general.string = item.group.code
                    store.send(.copyCodeTapped)
                },
                onKakaoShareTap: { store.send(.kakaoShareTapped) },
                onExitTap: { store.send(.exitGroupTapped) }
            )
        }
        .mLoading(isPresent: store.isLoading)
        .mAlert(store.scope(state: \.alertState, action: \.alertAction)) {
            alertView
        }
    }
}

// MARK: - 기본 화면

private extension GroupManagementView {
    var navigationBar: some View {
        MNavigationBar(
            title: "그룹 관리",
            onBackTap: { store.send(.backButtonTapped) }
        )
        .overlay(alignment: .trailing) {
            if store.canEditOrder {
                textButton("순서 편집", color: .gray8) {
                    store.send(.orderEditButtonTapped)
                }
                .padding(.trailing, 24)
            }
        }
    }

    var groupList: some View {
        ScrollView {
            VStack(spacing: GroupCardLayout.spacing) {
                ForEach(store.groups, id: \.groupId) { group in
                    groupCard(group)
                }
            }
            .padding(.horizontal, GroupCardLayout.horizontalPadding)
            .padding(.vertical, GroupCardLayout.verticalPadding)
        }
    }

    func groupCard(_ group: GroupModel) -> some View {
        HStack(spacing: 0) {
            GroupCardInfoView(group: group)

            Spacer(minLength: 8)

            Button {
                store.send(.moreButtonTapped(group))
            } label: {
                Image.icMore
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(Color.gray5)
                    .frame(width: 24, height: 24)
                    .padding(4)
                    .contentShape(Rectangle())
            }
        }
        .groupCardStyle()
    }
}

// MARK: - 순서 편집

private extension GroupManagementView {
    var orderEditNavigationBar: some View {
        ZStack {
            MText(
                "그룹 순서 편집",
                style: .b6,
                color: .gray9
            )

            HStack(spacing: 0) {
                textButton("취소", color: .gray6) {
                    store.send(.orderEditCancelTapped)
                }

                Spacer()

                textButton("완료", color: .main) {
                    store.send(.orderEditDoneTapped)
                }
            }
        }
        .padding(.horizontal, 24)
        .frame(height: 48)
        .background(Color.systemWhite)
    }

    var orderEditList: some View {
        GroupOrderEditList(groups: store.editingGroups ?? []) { source, destination in
            store.send(.groupsMoved(from: source, to: destination))
        }
    }
}

// MARK: - 공통

private extension GroupManagementView {
    struct MenuItem: Identifiable {
        let group: GroupModel
        var id: Int { group.groupId }
    }

    var menuItem: Binding<MenuItem?> {
        Binding(
            get: { store.menuGroup.map(MenuItem.init(group:)) },
            set: { item in
                if item == nil, store.menuGroup != nil {
                    store.send(.menuDismissed)
                }
            }
        )
    }

    func textButton(
        _ title: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            MText(title, style: .b7, color: color)
                .padding(.vertical, 12)
                .contentShape(Rectangle())
        }
    }

    var copiedMessage: some View {
        MText(
            "그룹 코드가 복사되었어요.",
            style: .c2,
            color: .systemWhite
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.gray9.opacity(0.9))
        .clipShape(Capsule())
        .padding(.bottom, 40)
        .transition(.opacity)
    }

    @ViewBuilder
    var alertView: some View {
        if let alertCase = store.alertCase {
            switch alertCase {
            case .exitConfirmation:
                MAlertContentView(
                    title: "정말 그룹에서 나가실건가요?",
                    contents: "그룹에서 나가면 모든 정보가 사라져요.",
                    leadingButton: MAlertButton("취소", style: .gray) {
                        store.send(.alertAction(.dismiss))
                    },
                    trailingButton: MAlertButton("그룹 나가기") {
                        store.send(.exitConfirmationTapped)
                    }
                )
            case let .error(networkError):
                CommonErrorAlertView(networkError) {
                    store.send(.alertAction(.dismiss))
                }
            }
        }
    }
}
