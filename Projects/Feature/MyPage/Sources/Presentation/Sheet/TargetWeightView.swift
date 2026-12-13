//
//  TargetWeightView.swift
//  MyPage
//
//  Created by Jaewift on 12/13/26.
//

import ComposableArchitecture
import CommonDomain
import DesignSystem
import SwiftUI

struct TargetWeightView: View {
    /// 피커(200pt)와 버튼 아래 여백을 디자인에 맞춘 높이입니다.
    private static let sheetHeight: CGFloat = 390

    @Bindable private var store: StoreOf<TargetWeightFeature>

    init(store: StoreOf<TargetWeightFeature>) {
        self.store = store
    }

    var body: some View {
        VStack(spacing: 0) {
            WeightWheelPicker(
                title: "목표 체중",
                selection: $store.targetWeightKg,
                selectableWeights: store.selectableWeights
            )
            .padding(.horizontal, 24)
            .padding(.top, 36)
            .padding(.bottom, 28)

            MButton(
                "변경 완료",
                style: .primary,
                horizontalPadding: 0,
                verticalPadding: 13,
                maxWidth: .infinity
            ) {
                store.send(.changeButtonTapped)
            }
            .padding(.horizontal, 24)

            Spacer()
        }
        .presentationDetents([
            .height(max(0, Self.sheetHeight - DeviceSizeManager.shared.bottomSafeAreaInset))
        ])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(36)
        .background(Color.systemWhite)
    }
}
