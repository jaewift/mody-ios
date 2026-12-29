//
//  MDimmedView.swift
//  DesignSystem
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI

/// 팝업 뒤에서 화면 전체를 어둡게 덮고, 뒤 화면의 터치를 막는 배경입니다.
public struct MDimmedView: View {
    private let onTap: () -> Void

    public init(onTap: @escaping () -> Void = {}) {
        self.onTap = onTap
    }

    public var body: some View {
        Color.systemBlack
            .opacity(0.6)
            .ignoresSafeArea()
            .contentShape(Rectangle())
            .onTapGesture(perform: onTap)
    }
}
