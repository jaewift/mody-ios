//
//  NoticeListFeature.swift
//  MyPage
//
//  Created by Jaewift on 12/13/26.
//

import Base
import CommonDomain
import ComposableArchitecture
import MyPageInterface

@Reducer
public struct NoticeListFeature {
    private static let pageSize = 20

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
        var notices: [NoticeSummary] = []
        var nextCursor: Int?
        var hasNext = false
        var isLoading = false
        var isLoadingNextPage = false
        var didLoad = false
        var error: NetworkError?
        var alertState = AlertFeature.State()

        public init() {}
    }

    public enum Action {
        case alertAction(AlertFeature.Action)
        case onAppear
        case backButtonTapped
        case noticeTapped(noticeId: Int)
        case loadNextPage
        case noticesFetched(NoticePage)
        case noticesFetchFailed(NetworkError)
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
                guard !state.didLoad else { return .none }
                state.didLoad = true
                state.isLoading = true
                return fetchNotices(cursor: nil)
            case .backButtonTapped:
                return .run { [router] _ in
                    await router(.back)
                }
            case let .noticeTapped(noticeId):
                return .run { [router] _ in
                    await router(.routeToNoticeDetail(noticeId: noticeId))
                }
            case .loadNextPage:
                guard state.hasNext, !state.isLoading, !state.isLoadingNextPage else {
                    return .none
                }
                state.isLoadingNextPage = true
                return fetchNotices(cursor: state.nextCursor)
            case let .noticesFetched(page):
                state.isLoading = false
                state.isLoadingNextPage = false
                state.notices += page.notices.filter { notice in
                    !state.notices.contains { $0.noticeId == notice.noticeId }
                }
                state.nextCursor = page.nextCursor
                // 커서가 없으면 더 불러올 수 없으므로 반복 요청을 막습니다.
                state.hasNext = page.hasNext && page.nextCursor != nil
                return .none
            case let .noticesFetchFailed(error):
                state.isLoading = false
                state.isLoadingNextPage = false
                state.hasNext = false
                state.error = error
                return .send(.alertAction(.present))
            }
        }
    }
}

private extension NoticeListFeature {
    func fetchNotices(cursor: Int?) -> Effect<Action> {
        .run { [myPageUseCase] send in
            do {
                let page = try await myPageUseCase.fetchNotices(cursor: cursor, size: Self.pageSize)
                await send(.noticesFetched(page))
            } catch {
                await send(.noticesFetchFailed(error as? NetworkError ?? .unknown))
            }
        }
    }
}
