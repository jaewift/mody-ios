//
//  View+Card.swift
//  DesignSystem
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI

private enum CardStyle {
    static let cornerRadius: CGFloat = 12
    static let selectedBorderWidth: CGFloat = 2
    static let popupHorizontalMargin: CGFloat = 36
}

public extension View {
    /// 화면 가운데에 뜨는 흰색 팝업 카드 모양을 입힙니다.
    func mPopupCard() -> some View {
        background(Color.systemWhite)
            .clipShape(RoundedRectangle(cornerRadius: CardStyle.cornerRadius))
            .hPadding(CardStyle.popupHorizontalMargin)
    }

    /// 여러 개 중 하나를 고르는 카드 모양을 입힙니다. 선택되면 강조 배경과 테두리를 보여줍니다.
    func mSelectionCard(isSelected: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: CardStyle.cornerRadius)

        return background(isSelected ? Color.main4 : Color.gray1)
            .clipShape(shape)
            .overlay {
                shape.strokeBorder(
                    isSelected ? Color.main : .clear,
                    lineWidth: CardStyle.selectedBorderWidth
                )
            }
            .contentShape(shape)
    }
}
