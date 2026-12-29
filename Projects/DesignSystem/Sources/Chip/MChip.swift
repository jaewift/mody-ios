//
//  MChip.swift
//  DesignSystem
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI

/// 상태나 분류를 짧게 보여주는 캡슐 모양 라벨입니다.
public struct MChip: View {
    public enum Style {
        /// 메인 색으로 강조하는 상태 칩입니다.
        case highlight
        /// 어두운 배경의 상태 칩입니다.
        case dark
        /// 테두리가 있는 분류 칩입니다.
        case outlined
    }

    private let title: String
    private let style: Style

    public init(_ title: String, style: Style = .highlight) {
        self.title = title
        self.style = style
    }

    public var body: some View {
        MText(title, style: style.typography, color: style.textColor)
            .hPadding(8)
            .vPadding(style.verticalPadding)
            .background(style.backgroundColor)
            .clipShape(Capsule())
            .overlay {
                if style == .outlined {
                    Capsule()
                        .stroke(Color.main0, lineWidth: 1)
                }
            }
    }
}

private extension MChip.Style {
    var typography: ModyTypography {
        switch self {
        case .highlight, .dark: .c2
        case .outlined: .c1
        }
    }

    var textColor: Color {
        switch self {
        case .highlight: .gray10
        case .dark: .systemWhite
        case .outlined: .gray8
        }
    }

    var backgroundColor: Color {
        switch self {
        case .highlight: .main
        case .dark: .gray9
        case .outlined: .main3
        }
    }

    var verticalPadding: CGFloat {
        switch self {
        case .highlight, .dark: 2
        case .outlined: 4
        }
    }
}
