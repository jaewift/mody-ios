//
//  NotificationEmptyView.swift
//  Main
//
//  Created by 김동준 on 7/24/26.
//

import SwiftUI
import DesignSystem

struct NotificationEmptyView: View {
    var body: some View {
        MEmptyView(
            image: .imgModyNotificationEmpty,
            title: "새로운 알림이 없어요.",
            description: "새로운 소식이 생기면 여기에서 알려드릴게요."
        )
        .greedyHeight()
    }
}
