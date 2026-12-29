//
//  MCTAButton.swift
//  DesignSystem
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI

/// 화면이나 시트 하단에서 가로를 꽉 채우는 주요 동작 버튼입니다.
/// 비활성화되면 `style`과 관계없이 회색으로 표시합니다.
public struct MCTAButton: View {
    private static let verticalPadding: CGFloat = 13
    private static let trailingIconSize = CGSize(width: 18, height: 18)

    private let title: String
    private let style: MButtonStyle
    private let isEnabled: Bool
    private let trailingIcon: Image?
    private let action: () -> Void

    public init(
        _ title: String,
        style: MButtonStyle = .primary,
        isEnabled: Bool = true,
        trailingIcon: Image? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.style = style
        self.isEnabled = isEnabled
        self.trailingIcon = trailingIcon
        self.action = action
    }

    public var body: some View {
        MButton(
            title,
            style: isEnabled ? style : .gray,
            isDisabled: !isEnabled,
            horizontalPadding: 0,
            verticalPadding: Self.verticalPadding,
            maxWidth: .infinity,
            trailingIcon: trailingIcon,
            trailingIconSize: Self.trailingIconSize,
            action: action
        )
    }
}
