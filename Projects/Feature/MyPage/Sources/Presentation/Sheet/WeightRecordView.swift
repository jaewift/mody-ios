//
//  WeightRecordView.swift
//  MyPage
//
//  Created by 김동준 on 7/16/26.
//

import ComposableArchitecture
import CommonDomain
import DesignSystem
import SwiftUI

struct WeightRecordView: View {
    @Bindable private var store: StoreOf<WeightRecordFeature>
    @FocusState private var isDateFieldFocused: Bool

    init(store: StoreOf<WeightRecordFeature>) {
        self.store = store
    }

    var body: some View {
        VStack(spacing: 0) {
            inputSection
                .padding(.top, 36)
                .padding(.bottom, 28)

            MButton(
                "기록 완료",
                style: store.isRecordButtonDisabled ? .gray : .primary,
                isDisabled: store.isRecordButtonDisabled,
                horizontalPadding: 0,
                verticalPadding: 13,
                maxWidth: .infinity
            ) {
                store.send(.recordButtonTapped)
            }
            .padding(.horizontal, 24)

            Spacer()
        }
        .presentationDetents([
            .height(max(0, 503 - DeviceSizeManager.shared.bottomSafeAreaInset))
        ])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(36)
        .background(Color.systemWhite)
    }
}

private extension WeightRecordView {
    var inputSection: some View {
        VStack(spacing: 16) {
            dateInputField

            weightPicker
        }
        .padding(.horizontal, 24)
    }

    var dateInputField: some View {
        VStack(alignment: .leading, spacing: 12) {
            MText(
                "날짜",
                style: .b7,
                color: .gray8,
                alignment: .leading
            )

            MTextField(
                $store.dateText,
                placeholder: "",
                cursorColor: .main,
                hasStroke: true,
                strokeColor: dateFieldStrokeColor,
                hasClearButton: !store.dateText.isEmpty,
                errorMessage: "날짜 형식이 맞지 않아요",
                isValid: store.isDateFormatValid,
                keyboardType: .decimalPad,
                focus: $isDateFieldFocused
            )
        }
    }

    var dateFieldStrokeColor: Color {
        guard store.isDateFormatValid else { return .systemError }

        return isDateFieldFocused ? .main : .gray2
    }

    var weightPicker: some View {
        WeightWheelPicker(
            title: "현재 체중",
            selection: $store.currentWeightKg,
            selectableWeights: store.selectableWeights
        )
    }
}
