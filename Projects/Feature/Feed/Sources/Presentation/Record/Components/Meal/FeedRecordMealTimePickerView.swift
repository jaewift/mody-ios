//
//  FeedRecordMealTimePickerView.swift
//  Feed
//
//  Created by 김동준 on 7/16/26.
//

import DesignSystem
import SwiftUI
import Util

struct FeedRecordMealTimePickerView: View {
    @State private var date: Date

    private let onDateChanged: (Date) -> Void
    private let locale = Date.koreanLocale
    private let calendar = Date.koreanCalendar

    init(
        date: Date,
        onDateChanged: @escaping (Date) -> Void
    ) {
        self._date = State(initialValue: date)
        self.onDateChanged = onDateChanged
    }

    var body: some View {
        MWheelDatePicker(
            selection: $date,
            displayedComponents: [.hourAndMinute],
            locale: locale,
            calendar: calendar,
            timeZone: calendar.timeZone
        )
        .clipped()
        .onChange(of: date) { _, newValue in
            onDateChanged(newValue)
        }
    }
}
