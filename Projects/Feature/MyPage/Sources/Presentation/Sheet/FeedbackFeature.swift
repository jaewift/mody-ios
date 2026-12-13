//
//  FeedbackFeature.swift
//  MyPage
//
//  Created by Jaewift on 12/13/26.
//

import ComposableArchitecture

@Reducer
public struct FeedbackFeature {
    @ObservableState
    public struct State: Equatable {
        /// 서버가 받는 의견 내용의 최대 글자 수입니다.
        static let maxContentLength = 1_000

        var selectedType: FeedbackType = .improvement
        var content = ""

        public init() {}

        var canSend: Bool {
            !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }

        var trimmedContent: String {
            content.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        static func limitedContent(_ content: String) -> String {
            String(content.prefix(maxContentLength))
        }
    }

    public enum Action: BindableAction {
        case binding(BindingAction<State>)
        case typeSelected(FeedbackType)
        case sendButtonTapped
    }

    public init() {}

    public var body: some ReducerOf<Self> {
        BindingReducer()
            .onChange(of: \.content) { _, newContent in
                Reduce { state, _ in
                    let limited = State.limitedContent(newContent)
                    if limited != newContent {
                        state.content = limited
                    }
                    return .none
                }
            }

        Reduce { state, action in
            switch action {
            case let .typeSelected(type):
                state.selectedType = type
                return .none
            case .binding, .sendButtonTapped:
                return .none
            }
        }
    }
}
