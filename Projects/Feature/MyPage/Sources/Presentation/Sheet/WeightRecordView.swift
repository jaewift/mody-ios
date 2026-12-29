//
//  WeightRecordView.swift
//  MyPage
//
//  Created by 김동준 on 7/16/26.
//

import Base
import ComposableArchitecture
import CommonDomain
import DesignSystem
import SwiftUI

struct WeightRecordView: View {
    private static let sheetHeight: CGFloat = 503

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

            MCTAButton("기록 완료", isEnabled: !store.isRecordButtonDisabled) {
                store.send(.recordButtonTapped)
            }
            .padding(.horizontal, 24)

            Spacer()
        }
        .sheetStyle(totalHeight: Self.sheetHeight)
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
