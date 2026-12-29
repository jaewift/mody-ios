//
//  MCheckIcon.swift
//  DesignSystem
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI

/// 선택 여부에 따라 색이 바뀌는 체크 표시입니다.
public struct MCheckIcon: View {
    private let isChecked: Bool
    private let uncheckedColor: Color
    private let size: CGFloat

    public init(
        isChecked: Bool,
        uncheckedColor: Color = .gray4,
        size: CGFloat = 24
    ) {
        self.isChecked = isChecked
        self.uncheckedColor = uncheckedColor
        self.size = size
    }

    public var body: some View {
        Image.icCheck
            .resizable()
            .renderingMode(.template)
            .foregroundStyle(isChecked ? Color.main0 : uncheckedColor)
            .frame(width: size, height: size)
    }
}
