//
//  GroupManagementMenuSheet.swift
//  ModyGroup
//
//  Created by Jaewift on 12/21/26.
//

import CommonDomain
import DesignSystem
import SwiftUI

/// 그룹 카드의 더보기 버튼을 누르면 뜨는 바텀시트입니다.
struct GroupManagementMenuSheet: View {
    private static let cornerRadius: CGFloat = 36

    private let group: GroupModel
    private let onCopyCodeTap: () -> Void
    private let onKakaoShareTap: () -> Void
    private let onExitTap: () -> Void

    @State private var contentHeight: CGFloat = 0

    init(
        group: GroupModel,
        onCopyCodeTap: @escaping () -> Void,
        onKakaoShareTap: @escaping () -> Void,
        onExitTap: @escaping () -> Void
    ) {
        self.group = group
        self.onCopyCodeTap = onCopyCodeTap
        self.onKakaoShareTap = onKakaoShareTap
        self.onExitTap = onExitTap
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            GroupCardInfoView(group: group)
                .padding(.bottom, 16)

            menuRow("그룹 코드 복사", hasDivider: true, action: onCopyCodeTap)
            menuRow("카카오톡으로 공유", hasDivider: true, action: onKakaoShareTap)
            menuRow("그룹 나가기", color: .systemError, action: onExitTap)
        }
        .padding(.horizontal, 24)
        .padding(.top, 36)
        .padding(.bottom, 24)
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.height
        } action: { height in
            contentHeight = height
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color.systemWhite)
        .presentationDetents([.height(contentHeight)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Self.cornerRadius)
    }
}

private extension GroupManagementMenuSheet {
    func menuRow(
        _ title: String,
        color: Color = .gray10,
        hasDivider: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            MText(
                title,
                style: .b7,
                color: color,
                alignment: .leading
            )
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 16)
            .contentShape(Rectangle())
        }
        .overlay(alignment: .bottom) {
            if hasDivider {
                Color.gray1
                    .frame(height: 1)
            }
        }
    }
}
