//
//  MWheelDatePicker.swift
//  DesignSystem
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI

/// 날짜나 시간을 고르는 휠 피커입니다.
public struct MWheelDatePicker: View {
    private static let height: CGFloat = 145

    @Binding private var selection: Date

    private let range: ClosedRange<Date>?
    private let displayedComponents: DatePickerComponents
    private let locale: Locale
    private let calendar: Calendar
    private let timeZone: TimeZone

    public init(
        selection: Binding<Date>,
        in range: ClosedRange<Date>? = nil,
        displayedComponents: DatePickerComponents,
        locale: Locale,
        calendar: Calendar,
        timeZone: TimeZone
    ) {
        self._selection = selection
        self.range = range
        self.displayedComponents = displayedComponents
        self.locale = locale
        self.calendar = calendar
        self.timeZone = timeZone
    }

    public var body: some View {
        picker
            .datePickerStyle(.wheel)
            .labelsHidden()
            .environment(\.locale, locale)
            .environment(\.calendar, calendar)
            .environment(\.timeZone, timeZone)
            .frame(height: Self.height)
    }
}

private extension MWheelDatePicker {
    @ViewBuilder
    var picker: some View {
        if let range {
            DatePicker(
                "",
                selection: $selection,
                in: range,
                displayedComponents: displayedComponents
            )
        } else {
            DatePicker(
                "",
                selection: $selection,
                displayedComponents: displayedComponents
            )
        }
    }
}
