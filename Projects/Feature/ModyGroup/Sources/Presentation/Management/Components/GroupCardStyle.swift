//
//  GroupCardStyle.swift
//  ModyGroup
//
//  Created by Jaewift on 12/21/26.
//

import DesignSystem
import SwiftUI

/// 그룹 관리 화면의 목록과 순서 편집 목록이 함께 쓰는 카드 레이아웃입니다.
enum GroupCardLayout {
    static let horizontalPadding: CGFloat = 20
    static let verticalPadding: CGFloat = 16
    static let spacing: CGFloat = 8
    static let cornerRadius: CGFloat = 12
    static let contentPadding = EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 12)
}

extension View {
    /// 회색 배경의 둥근 그룹 카드 모양을 입힙니다.
    func groupCardStyle() -> some View {
        padding(GroupCardLayout.contentPadding)
            .background(Color.gray1)
            .clipShape(RoundedRectangle(cornerRadius: GroupCardLayout.cornerRadius))
    }
}
