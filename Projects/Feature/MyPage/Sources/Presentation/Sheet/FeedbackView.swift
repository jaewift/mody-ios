//
//  FeedbackView.swift
//  MyPage
//
//  Created by Jaewift on 12/13/26.
//

import ComposableArchitecture
import CommonDomain
import DesignSystem
import SwiftUI

struct FeedbackView: View {
    private enum Metric {
        static let sheetHeight: CGFloat = 496
        static let radioSize: CGFloat = 20
        static let selectedRadioLineWidth: CGFloat = 6
        static let unselectedRadioLineWidth: CGFloat = 1.5
        static let editorHeight: CGFloat = 100
    }

    @Bindable private var store: StoreOf<FeedbackFeature>
    @FocusState private var isEditorFocused: Bool

    init(store: StoreOf<FeedbackFeature>) {
        self.store = store
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
                .padding(.top, 36)

            typeOptions
                .padding(.top, 24)

            contentEditor
                .padding(.top, 20)

            MButton(
                "의견 보내기",
                style: store.canSend ? .primary : .gray,
                isDisabled: !store.canSend,
                horizontalPadding: 0,
                verticalPadding: 13,
                maxWidth: .infinity
            ) {
                isEditorFocused = false
                store.send(.sendButtonTapped)
            }
            .padding(.top, 20)

            Spacer()
        }
        .padding(.horizontal, 24)
        .presentationDetents([
            .height(max(0, Metric.sheetHeight - DeviceSizeManager.shared.bottomSafeAreaInset))
        ])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(36)
        .background(Color.systemWhite)
        .contentShape(Rectangle())
        .onTapGesture { isEditorFocused = false }
    }
}

private extension FeedbackView {
    var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            MText(
                "모디에게 의견 보내기",
                style: .h3,
                color: .gray10,
                alignment: .leading
            )

            MText(
                "모디를 사용하면서 느낀 점을 자유롭게 알려주세요!",
                style: .c2,
                color: .gray5,
                alignment: .leading
            )
        }
    }

    var typeOptions: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(FeedbackType.allCases, id: \.self) { type in
                typeOption(type)
            }
        }
    }

    func typeOption(_ type: FeedbackType) -> some View {
        let isSelected = store.selectedType == type

        return Button {
            store.send(.typeSelected(type))
        } label: {
            HStack(spacing: 10) {
                Circle()
                    .strokeBorder(
                        isSelected ? Color.gray10 : Color.gray2,
                        lineWidth: isSelected
                            ? Metric.selectedRadioLineWidth
                            : Metric.unselectedRadioLineWidth
                    )
                    .frame(width: Metric.radioSize, height: Metric.radioSize)

                MText(
                    type.title,
                    style: .b7,
                    color: .gray9,
                    alignment: .leading
                )
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    var contentEditor: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $store.content)
                .font(ModyTypography.b7.token.swiftUIFont)
                .foregroundStyle(Color.gray10)
                .tint(Color.main)
                .scrollContentBackground(.hidden)
                .focused($isEditorFocused)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)

            if store.content.isEmpty {
                MText(
                    "여러분의 의견을 들려주세요!",
                    style: .b7,
                    color: .gray4,
                    alignment: .leading
                )
                .padding(.horizontal, 17)
                .padding(.vertical, 16)
                .allowsHitTesting(false)
            }
        }
        .frame(height: Metric.editorHeight)
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray2, lineWidth: 1)
        }
    }
}
