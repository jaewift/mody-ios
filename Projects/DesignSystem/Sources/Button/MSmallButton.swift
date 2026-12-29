//
//  MSmallButton.swift
//  DesignSystem
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI

/// 카드나 리스트 행 안에서 쓰는 모서리 8의 작은 버튼입니다.
public struct MSmallButton: View {
    public enum Style {
        case primary
        case dark
        case gray
    }

    public enum Width: Equatable {
        /// 글자 길이에 맞춥니다.
        case hug
        case fixed(CGFloat)
        /// 가로를 꽉 채우고, 글자와 높이도 한 단계 크게 표시합니다.
        case fill
    }

    private static let cornerRadius: CGFloat = 8
    private static let iconSize: CGFloat = 20

    private let title: String
    private let style: Style
    private let width: Width
    private let leadingIcon: Image?
    private let action: () -> Void

    public init(
        _ title: String,
        style: Style = .primary,
        width: Width = .hug,
        leadingIcon: Image? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.style = style
        self.width = width
        self.leadingIcon = leadingIcon
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            sizedLabel
                .background(style.backgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: Self.cornerRadius))
        }
    }
}

private extension MSmallButton {
    @ViewBuilder
    var sizedLabel: some View {
        switch width {
        case .hug:
            label(textStyle: .c1)
                .vPadding(7)
                .hPadding(leadingIcon == nil ? 12 : 8)
        case let .fixed(width):
            label(textStyle: .c1)
                .vPadding(7)
                .width(width)
        case .fill:
            label(textStyle: .b6)
                .vPadding(9)
                .greedyWidth()
        }
    }

    func label(textStyle: ModyTypography) -> some View {
        HStack(spacing: 2) {
            if let leadingIcon {
                leadingIcon
                    .resizable()
                    .frame(width: Self.iconSize, height: Self.iconSize)
            }

            MText(title, style: textStyle, color: style.textColor)
        }
    }
}

private extension MSmallButton.Style {
    var backgroundColor: Color {
        switch self {
        case .primary: .main
        case .dark: .gray9
        case .gray: .gray3
        }
    }

    var textColor: Color {
        switch self {
        case .primary: .gray10
        case .dark, .gray: .systemWhite
        }
    }
}
