//
//  MLoadingOverlayView.swift
//  DesignSystem
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI

/// 화면 전체를 어둡게 덮는 로딩 화면입니다.
public struct MLoadingOverlayView: View {
    public init() {}

    public var body: some View {
        MLoadingIndicatorView()
            .greedyFrame()
            .background(Color.systemBlack.opacity(0.6))
    }
}
