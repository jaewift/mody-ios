//
//  View+Sheet.swift
//  Base
//
//  Created by Jaewift on 12/29/26.
//

import CommonDomain
import DesignSystem
import SwiftUI

public enum SheetStyle {
    public static let cornerRadius: CGFloat = 36
}

public extension View {
    /// 바텀시트의 높이, 핸들, 모서리, 배경을 공통 스타일로 맞춥니다.
    func sheetStyle(height: CGFloat) -> some View {
        background(Color.systemWhite)
            .presentationDetents([.height(height)])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(SheetStyle.cornerRadius)
    }

    /// 하단 안전 영역까지 포함한 디자인 높이로 바텀시트 스타일을 맞춥니다.
    @MainActor
    func sheetStyle(totalHeight: CGFloat) -> some View {
        sheetStyle(
            height: max(0, totalHeight - DeviceSizeManager.shared.bottomSafeAreaInset)
        )
    }
}
