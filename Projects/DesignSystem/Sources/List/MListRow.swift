//
//  MListRow.swift
//  DesignSystem
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI

/// 화면 너비를 꽉 채우는 리스트 행의 공통 틀입니다. 왼쪽 내용과 오른쪽 액세서리를 받습니다.
public struct MListRow<Content: View, Accessory: View>: View {
    private static var horizontalPadding: CGFloat { 24 }
    private static var verticalPadding: CGFloat { 20 }

    private let height: CGFloat?
    private let hasDivider: Bool
    private let content: Content
    private let accessory: Accessory

    /// - Parameter height: 지정하면 위아래 여백 대신 고정 높이를 씁니다.
    public init(
        height: CGFloat? = nil,
        hasDivider: Bool = false,
        @ViewBuilder content: () -> Content,
        @ViewBuilder accessory: () -> Accessory
    ) {
        self.height = height
        self.hasDivider = hasDivider
        self.content = content()
        self.accessory = accessory()
    }

    public var body: some View {
        HStack(spacing: 0) {
            content
            Spacer()
            accessory
        }
        .vPadding(height == nil ? Self.verticalPadding : 0)
        .frame(height: height)
        .hPadding(Self.horizontalPadding)
        .overlay(alignment: .bottom) {
            if hasDivider {
                MDivider()
            }
        }
        .contentShape(Rectangle())
    }
}

/// 다음 화면으로 이동하는 행의 오른쪽 화살표입니다.
public struct MListRowArrow: View {
    public init() {}

    public var body: some View {
        Image.icRightArrow
            .resizable()
            .renderingMode(.template)
            .foregroundStyle(Color.gray4)
            .frame(width: 24, height: 24)
    }
}
