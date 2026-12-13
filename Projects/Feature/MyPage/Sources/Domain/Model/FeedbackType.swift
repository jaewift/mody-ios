//
//  FeedbackType.swift
//  MyPage
//
//  Created by Jaewift on 12/13/26.
//

/// 모디에 의견 남기기의 의견 종류입니다. 화면에는 선언 순서대로 보여줍니다.
public enum FeedbackType: String, CaseIterable, Equatable, Sendable {
    case improvement = "IMPROVEMENT"
    case featureRequest = "FEATURE_REQUEST"
    case bug = "BUG"
    case other = "OTHER"

    var title: String {
        switch self {
        case .improvement:
            return "개선했으면 하는 점이 있어요"
        case .featureRequest:
            return "새로운 기능을 제안하고 싶어요"
        case .bug:
            return "오류가 발생했어요"
        case .other:
            return "그 외 의견을 남기고 싶어요"
        }
    }
}
