//
//  WeightWheelPicker.swift
//  MyPage
//
//  Created by Jaewift on 12/13/26.
//

import DesignSystem
import SwiftUI
import UIKit

/// 체중 휠 피커에서 고를 수 있는 kg 범위입니다.
enum WeightPickerRange {
    static let kilograms = 20...150
}

/// 체중 기록·목표 체중 시트에서 함께 쓰는 kg 단위 휠 피커입니다.
/// 선택 영역 모양과 줄 간격을 디자인에 맞추기 위해 UIPickerView를 감싸 씁니다.
struct WeightWheelPicker: View {
    fileprivate enum Metric {
        static let wheelWidth: CGFloat = 100
        static let wheelHeight: CGFloat = 200
        static let rowHeight: CGFloat = 40
        static let highlightWidth: CGFloat = 80
        static let highlightHeight: CGFloat = 40
        static let highlightCornerRadius: CGFloat = 8
    }

    let title: String
    @Binding var selection: Int
    let selectableWeights: ClosedRange<Int>

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MText(
                title,
                style: .b7,
                color: .gray8,
                alignment: .leading
            )

            HStack(spacing: 4) {
                ZStack {
                    RoundedRectangle(cornerRadius: Metric.highlightCornerRadius)
                        .fill(Color.gray1)
                        .frame(width: Metric.highlightWidth, height: Metric.highlightHeight)

                    WeightPickerWheel(
                        selection: $selection,
                        values: Array(selectableWeights)
                    )
                }
                .frame(width: Metric.wheelWidth, height: Metric.wheelHeight)
                .clipped()

                MText(
                    "kg",
                    style: .b7,
                    color: .gray4
                )
            }
            .frame(maxWidth: .infinity)
        }
    }
}

/// 시스템 선택 표시를 숨기고 줄 높이를 지정한 UIPickerView입니다.
private struct WeightPickerWheel: UIViewRepresentable {
    @Binding var selection: Int
    let values: [Int]

    func makeCoordinator() -> Coordinator {
        Coordinator(selection: $selection, values: values)
    }

    func makeUIView(context: Context) -> UIPickerView {
        let pickerView = ClearSelectionPickerView()
        pickerView.dataSource = context.coordinator
        pickerView.delegate = context.coordinator
        pickerView.backgroundColor = .clear
        selectRow(for: selection, in: pickerView, animated: false)
        return pickerView
    }

    func updateUIView(_ pickerView: UIPickerView, context: Context) {
        context.coordinator.selection = $selection
        selectRow(for: selection, in: pickerView, animated: false)
    }

    private func selectRow(for value: Int, in pickerView: UIPickerView, animated: Bool) {
        guard let row = values.firstIndex(of: value),
              pickerView.selectedRow(inComponent: 0) != row else {
            return
        }
        pickerView.selectRow(row, inComponent: 0, animated: animated)
    }

    final class Coordinator: NSObject, UIPickerViewDataSource, UIPickerViewDelegate {
        var selection: Binding<Int>
        private let values: [Int]

        init(selection: Binding<Int>, values: [Int]) {
            self.selection = selection
            self.values = values
        }

        func numberOfComponents(in pickerView: UIPickerView) -> Int {
            1
        }

        func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
            values.count
        }

        func pickerView(_ pickerView: UIPickerView, rowHeightForComponent component: Int) -> CGFloat {
            WeightWheelPicker.Metric.rowHeight
        }

        func pickerView(
            _ pickerView: UIPickerView,
            viewForRow row: Int,
            forComponent component: Int,
            reusing view: UIView?
        ) -> UIView {
            let label = (view as? UILabel) ?? UILabel()
            label.text = "\(values[row])"
            label.font = ModyTypography.b1.token.uiFont
            label.textColor = .gray10
            label.textAlignment = .center
            return label
        }

        func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
            guard values.indices.contains(row) else { return }
            selection.wrappedValue = values[row]
        }
    }
}

/// 기본 회색 선택 표시를 지우고, 대신 SwiftUI에서 그린 둥근 배경을 보여줍니다.
private final class ClearSelectionPickerView: UIPickerView {
    override func layoutSubviews() {
        super.layoutSubviews()
        // 첫 번째 하위 뷰는 숫자 목록이고, 나머지는 시스템 선택 표시입니다.
        subviews.dropFirst().forEach { $0.backgroundColor = .clear }
    }
}
