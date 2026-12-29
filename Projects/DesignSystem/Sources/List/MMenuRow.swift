//
//  MMenuRow.swift
//  DesignSystem
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI

/// 제목 하나로 된, 누를 수 있는 메뉴 행입니다.
public struct MMenuRow: View {
    private let title: String
    private let color: Color
    private let hasArrow: Bool
    private let hasDivider: Bool
    private let action: () -> Void

    public init(
        _ title: String,
        color: Color = .gray9,
        hasArrow: Bool = true,
        hasDivider: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.color = color
        self.hasArrow = hasArrow
        self.hasDivider = hasDivider
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            MListRow(hasDivider: hasDivider) {
                MText(title, style: .b4, color: color, alignment: .leading)
            } accessory: {
                if hasArrow {
                    MListRowArrow()
                }
            }
        }
    }
}
