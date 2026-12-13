//
//  NotificationFeature.swift
//  Main
//
//  Created by 김동준 on 7/24/26.
//

import Base
import CommonDomain
import ComposableArchitecture
import CoreAnalyticsInterface
import CoreNotificationInterface
import FeedInterface
import Foundation

@Reducer
struct NotificationFeature {
    private let notificationUseCase: NotificationUseCaseProtocol
    private let analyticsUseCase: AnalyticsUseCaseProtocol
    private let router: @MainActor (NotificationRoute) -> Void

    init(
        notificationUseCase: NotificationUseCaseProtocol,
        analyticsUseCase: AnalyticsUseCaseProtocol,
        router: @escaping @MainActor (NotificationRoute) -> Void
    ) {
        self.notificationUseCase = notificationUseCase
        self.analyticsUseCase = analyticsUseCase
        self.router = router
    }

    @ObservableState
    struct State: Equatable {
        enum AlertCase: Equatable {
            case error(NetworkError)
        }

        var alertCase: AlertCase?
        var alertState = AlertFeature.State()
        var notifications: [NotificationItem] = []
        var nextCursor: Int?
        var hasNext = false
        var isLoading = false
        var isLoadingNextPage = false
        var didLoad = false

        var isNotificationEmpty: Bool {
            didLoad && !isLoading && notifications.isEmpty
        }

        init() {}
    }

    enum Action {
        case alertAction(AlertFeature.Action)
        case onAppear
        case backButtonTapped
        case notificationTapped(NotificationItem)
        case loadNextPage
        case notificationsFetched(NotificationPage)
        case showAlert(State.AlertCase)
    }

    var body: some ReducerOf<Self> {
        Scope(state: \.alertState, action: \.alertAction) {
            AlertFeature()
        }

        Reduce { state, action in
            switch action {
            case .alertAction(.dismiss):
                state.alertCase = nil
                return .none
            case .alertAction:
                return .none
            case .backButtonTapped:
                return .run { [router] _ in
                    await router(.back)
                }
            case let .notificationTapped(item):
                guard let destination = Self.destination(for: item) else { return .none }
                analyticsUseCase.log(
                    MainAnalyticsEvent.notificationNavigationSelected(type: item.type)
                )
                return .run { [router] _ in
                    await router(destination)
                }
            case .onAppear:
                guard !state.didLoad else { return .none }
                state.didLoad = true
                state.isLoading = true

                return .run { send in
                    await send(fetchNotifications(cursor: nil))
                }
            case let .notificationsFetched(page):
                state.isLoading = false
                state.isLoadingNextPage = false
                state.nextCursor = page.nextCursor
                state.hasNext = page.hasNext

                if state.notifications.isEmpty {
                    state.notifications = page.notifications
                } else {
                    state.notifications.append(contentsOf: page.notifications)
                }

                return .none
            case .loadNextPage:
                guard
                    state.hasNext,
                    !state.isLoading,
                    !state.isLoadingNextPage
                else {
                    return .none
                }

                state.isLoadingNextPage = true
                let nextCursor = state.nextCursor

                return .run { send in
                    await send(fetchNotifications(cursor: nextCursor))
                }
            case let .showAlert(alertCase):
                state.isLoading = false
                state.isLoadingNextPage = false
                state.alertCase = alertCase
                return .send(.alertAction(.present))
            }
        }
    }
}

extension NotificationFeature {
    /// 알림을 눌렀을 때 이동할 곳입니다. 이동할 곳이 없으면 nil입니다.
    /// 기록 상세 링크(`/groups/{groupId}/records/{recordId}`)가 있으면 알림 종류와 관계없이 먼저 따릅니다.
    static func destination(for item: NotificationItem) -> NotificationRoute? {
        if case let .recordDetail(groupId, recordId, date)? = NotificationLink(rawValue: item.link) {
            return .recordDetail(groupId: groupId, recordId: recordId, date: date)
        }

        switch item.type {
        case .groupMemberJoined, .groupRecordStreakRisk, .buddyNudge,
             .buddyMealRecorded, .buddyExerciseRecorded:
            return .feed
        case .exerciseReminder:
            return .record(.exercise)
        case .mealReminder:
            return .record(.meal)
        case .stepChallengeCompleted, .weeklyChallengeCompleted:
            return .challenge
        case .commentCreated:
            // 8~9월 초기 댓글 알림은 groupId 없는 예전 링크라 상세로 이동할 수 없습니다.
            return nil
        }
    }
}

private extension NotificationFeature {

    func fetchNotifications(cursor: Int?) async -> Action {
        do {
            let page = try await notificationUseCase.getNotifications(
                cursor: cursor,
                size: 15,
                allRead: true
            )
            return .notificationsFetched(page)
        } catch {
            return .showAlert(.error(error as? NetworkError ?? .unknown))
        }
    }
}

// TODO: MicroFeature로 구조 바꾸면서 빠질 예정
enum NotificationRoute: Equatable {
    case back
    case feed
    case challenge
    case record(FeedRecordType)
    case recordDetail(groupId: Int, recordId: Int, date: String?)
}
