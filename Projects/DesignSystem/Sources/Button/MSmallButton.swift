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

    public enum Size {
        case small
        case medium
    }

    public enum Width {
        /// 글자 길이에 맞춥니다.
        case hug
        case fixed(CGFloat)
        /// 가로를 꽉 채웁니다.
        case fill
    }

    private static let cornerRadius: CGFloat = 8
    private static let iconSize: CGFloat = 20

    private let title: String
    private let style: Style
    private let size: Size
    private let width: Width
    private let leadingIcon: Image?
    private let action: () -> Void

    public init(
        _ title: String,
        style: Style = .primary,
        size: Size = .small,
        width: Width = .hug,
        leadingIcon: Image? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.style = style
        self.size = size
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
            label.hPadding(horizontalPadding)
        case let .fixed(width):
            label.width(width)
        case .fill:
            label.greedyWidth()
        }
    }

    var horizontalPadding: CGFloat {
        size == .small && leadingIcon == nil ? 12 : 8
    }

    var label: some View {
        HStack(spacing: 2) {
            if let leadingIcon {
                leadingIcon
                    .resizable()
                    .frame(width: Self.iconSize, height: Self.iconSize)
            }

            MText(title, style: size.typography, color: style.textColor)
        }
        .vPadding(size.verticalPadding)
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

private extension MSmallButton.Size {
    var typography: ModyTypography {
        switch self {
        case .small: .c1
        case .medium: .b6
        }
    }

    var verticalPadding: CGFloat {
        switch self {
        case .small: 7
        case .medium: 9
        }
    }
}
