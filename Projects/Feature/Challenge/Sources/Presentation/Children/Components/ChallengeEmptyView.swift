//
//  ChallengeEmptyView.swift
//  Challenge
//
//  Created by 김동준 on 8/6/26.
//

import DesignSystem
import SwiftUI

struct ChallengeEmptyView: View {
    private let isStreakEmpty: Bool
    
    init(isStreakEmpty: Bool) {
        self.isStreakEmpty = isStreakEmpty
    }
    
    var body: some View {
        MEmptyView(
            image: image,
            imageSpacing: 12,
            title: "아직 함께하는 멤버가 없어요",
            description: description
        )
    }
    
    private var image: Image {
        isStreakEmpty
        ? Image.imgModyStreakEmpty
        : Image.imgModyChallengeEmpty
    }
    
    private var description: String {
        isStreakEmpty
        ? "멤버를 초대하면 연속 기록을 시작할 수 있어요!"
        : "멤버를 초대하면 챌린지를 시작할 수 있어요!"
    }
}
