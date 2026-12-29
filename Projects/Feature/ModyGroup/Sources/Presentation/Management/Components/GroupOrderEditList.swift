//
//  GroupOrderEditList.swift
//  ModyGroup
//
//  Created by Jaewift on 12/21/26.
//

import Base
import CommonDomain
import DesignSystem
import SwiftUI

/// 카드 안의 핸들을 끌어 그룹 순서를 바꾸는 목록입니다.
/// `List`의 기본 이동은 들어 올린 행이 사각형으로 보여서, 둥근 카드 모양을 유지하도록 직접 구현합니다.
struct GroupOrderEditList: View {
    private enum Layout {
        static let handleSize: CGFloat = 32
        static let liftedScale: CGFloat = 1.02
        static let liftedShadowOpacity: Double = 0.12
    }

    private let groups: [GroupModel]
    private let onMove: (IndexSet, Int) -> Void

    @State private var draggingGroupID: Int?
    /// 드래그 중인 카드가 현재 자리에서 떨어진 거리입니다.
    @State private var dragOffset: CGFloat = 0
    /// 드래그 도중 순서가 바뀌며 카드 자리가 이동한 누적 거리입니다.
    @State private var movedDistance: CGFloat = 0
    @State private var cardHeight: CGFloat = 0

    init(
        groups: [GroupModel],
        onMove: @escaping (IndexSet, Int) -> Void
    ) {
        self.groups = groups
        self.onMove = onMove
    }

    var body: some View {
        ScrollView {
            VStack(spacing: GroupCardLayout.spacing) {
                ForEach(groups, id: \.groupId) { group in
                    card(group)
                }
            }
            .padding(.horizontal, GroupCardLayout.horizontalPadding)
            .padding(.vertical, GroupCardLayout.verticalPadding)
        }
        .scrollDisabled(draggingGroupID != nil)
    }
}

private extension GroupOrderEditList {
    func card(_ group: GroupModel) -> some View {
        let isDragging = draggingGroupID == group.groupId

        return HStack(spacing: 0) {
            GroupInfoView(group: group)

            Spacer(minLength: 8)

            Image(systemName: "line.3.horizontal")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color.gray6)
                .frame(width: Layout.handleSize, height: Layout.handleSize)
                .contentShape(Rectangle())
                .gesture(reorderGesture(for: group))
        }
        .groupCardStyle()
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.height
        } action: { height in
            cardHeight = height
        }
        .shadow(
            color: .black.opacity(isDragging ? Layout.liftedShadowOpacity : 0),
            radius: 8,
            y: 4
        )
        .scaleEffect(isDragging ? Layout.liftedScale : 1)
        .offset(y: isDragging ? dragOffset : 0)
        .zIndex(isDragging ? 1 : 0)
        // 순서가 바뀔 때 다른 카드만 애니메이션으로 비켜나고,
        // 끌고 있는 카드는 손가락을 그대로 따라가도록 자리 이동 애니메이션을 끕니다.
        .transaction(value: groups.map(\.groupId)) { transaction in
            if isDragging {
                transaction.animation = nil
            }
        }
    }

    func reorderGesture(for group: GroupModel) -> some Gesture {
        // 핸들은 카드와 함께 움직이므로, 로컬 좌표로 재면 이동량이 흔들립니다.
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .onChanged { value in
                if draggingGroupID == nil {
                    withAnimation(.easeOut(duration: 0.15)) {
                        draggingGroupID = group.groupId
                    }
                    movedDistance = 0
                }

                dragOffset = value.translation.height - movedDistance
                moveDraggingGroupIfNeeded()
            }
            .onEnded { _ in
                withAnimation(.spring(duration: 0.25)) {
                    draggingGroupID = nil
                    dragOffset = 0
                }
                movedDistance = 0
            }
    }

    /// 카드가 이웃 카드의 절반을 넘어가면 한 칸 이동합니다.
    func moveDraggingGroupIfNeeded() {
        guard
            let draggingGroupID,
            let index = groups.firstIndex(where: { $0.groupId == draggingGroupID })
        else { return }

        let stride = cardHeight + GroupCardLayout.spacing
        guard stride > 0 else { return }

        if dragOffset > stride / 2, index < groups.count - 1 {
            withAnimation(.easeInOut(duration: 0.2)) {
                onMove(IndexSet(integer: index), index + 2)
            }
            movedDistance += stride
            dragOffset -= stride
        } else if dragOffset < -stride / 2, index > 0 {
            withAnimation(.easeInOut(duration: 0.2)) {
                onMove(IndexSet(integer: index), index - 1)
            }
            movedDistance -= stride
            dragOffset += stride
        }
    }
}
