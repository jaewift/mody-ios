//
//  MNavigationBarTextButton.swift
//  DesignSystem
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI

/// 내비게이션 바에 놓는 글자 버튼입니다.
public struct MNavigationBarTextButton: View {
    private let title: String
    private let style: ModyTypography
    private let color: Color
    private let action: () -> Void

    public init(
        _ title: String,
        style: ModyTypography = .b7,
        color: Color = .gray8,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.style = style
        self.color = color
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            MText(title, style: style, color: color)
                .vPadding(12)
                .contentShape(Rectangle())
        }
    }
}
