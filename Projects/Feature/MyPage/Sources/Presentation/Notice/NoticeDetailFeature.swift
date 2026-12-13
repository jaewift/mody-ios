//
//  NoticeDetailFeature.swift
//  MyPage
//
//  Created by Jaewift on 12/13/26.
//

import Base
import CommonDomain
import ComposableArchitecture
import MyPageInterface

@Reducer
public struct NoticeDetailFeature {
    private let myPageUseCase: MyPageUseCase
    private let router: @MainActor (MyPageNoticeRoute) -> Void

    public init(
        myPageUseCase: MyPageUseCase,
        router: @escaping @MainActor (MyPageNoticeRoute) -> Void
    ) {
        self.myPageUseCase = myPageUseCase
        self.router = router
    }

    @ObservableState
    public struct State: Equatable {
        let noticeId: Int
        var notice: NoticeDetail?
        var isLoading = false
        var error: NetworkError?
        var alertState = AlertFeature.State()

        public init(noticeId: Int) {
            self.noticeId = noticeId
        }
    }

    public enum Action {
        case alertAction(AlertFeature.Action)
        case onAppear
        case backButtonTapped
        case noticeFetched(NoticeDetail)
        case noticeFetchFailed(NetworkError)
    }

    public var body: some ReducerOf<Self> {
        Scope(state: \.alertState, action: \.alertAction) {
            AlertFeature()
        }

        Reduce { state, action in
            switch action {
            case .alertAction(.dismiss):
                state.error = nil
                return .none
            case .alertAction:
                return .none
            case .onAppear:
                guard state.notice == nil, !state.isLoading else { return .none }
                state.isLoading = true
                let noticeId = state.noticeId

                return .run { [myPageUseCase] send in
                    do {
                        let notice = try await myPageUseCase.fetchNoticeDetail(noticeId: noticeId)
                        await send(.noticeFetched(notice))
                    } catch {
                        await send(.noticeFetchFailed(error as? NetworkError ?? .unknown))
                    }
                }
            case .backButtonTapped:
                return .run { [router] _ in
                    await router(.back)
                }
            case let .noticeFetched(notice):
                state.isLoading = false
                state.notice = notice
                return .none
            case let .noticeFetchFailed(error):
                state.isLoading = false
                state.error = error
                return .send(.alertAction(.present))
            }
        }
    }
}
