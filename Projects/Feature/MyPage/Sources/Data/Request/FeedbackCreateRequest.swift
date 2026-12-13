//
//  FeedbackCreateRequest.swift
//  MyPage
//
//  Created by Jaewift on 12/13/26.
//

struct FeedbackCreateRequest: Encodable, Equatable {
    let feedbackType: String
    let content: String

    init(feedbackType: FeedbackType, content: String) {
        self.feedbackType = feedbackType.rawValue
        self.content = content
    }
}
