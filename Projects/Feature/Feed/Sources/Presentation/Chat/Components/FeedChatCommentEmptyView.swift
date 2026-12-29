//
//  FeedChatCommentEmptyView.swift
//  Feed
//
//  Created by Jaewift on 11/12/26.
//

import DesignSystem
import SwiftUI

/// 피드에 댓글이 하나도 없을 때 댓글 목록 자리에 보여주는 안내 화면입니다.
struct FeedChatCommentEmptyView: View {
    var body: some View {
        MEmptyView(
            image: .imgModyCommentEmpty,
            imageSize: CGSize(width: 45, height: 57),
            title: "아직 응원 댓글이 없어요",
            description: "첫 응원 한마디를 남겨보세요!"
        )
        .padding(.top, 90)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
