//
//  MDivider.swift
//  DesignSystem
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI

/// 가로 구분선입니다. 행 사이에는 기본 두께를, 섹션 사이에는 `sectionThickness`를 씁니다.
public struct MDivider: View {
    public static let sectionThickness: CGFloat = 6

    private let color: Color
    private let thickness: CGFloat

    public init(color: Color = .gray1, thickness: CGFloat = 1) {
        self.color = color
        self.thickness = thickness
    }

    public var body: some View {
        Rectangle()
            .fill(color)
            .frame(height: thickness)
    }
}
