//
//  GroupParticipateFeature.swift
//  ModyGroup
//
//  Created by 김동준 on 6/26/26
//

import Base
import ComposableArchitecture
import CommonDomain
import CoreAnalyticsInterface
import ModyGroupInterface

@Reducer
public struct GroupParticipateFeature {
    private let groupUseCase: GroupUseCaseProtocol
    private let analyticsUseCase: AnalyticsUseCaseProtocol
    
    @ObservableState
    public struct State: Equatable {
        public enum AlertCase: Equatable {
            case error(NetworkError)
            /// 그룹 최대 인원(GROUP304)을 넘어 참여할 수 없는 경우입니다.
            case groupLimitExceeded
        }
        
        enum JoinError: Equatable {
            case notFound
            case groupLimitExceeded
            
            var message: String {
                switch self {
                case .notFound: "존재하지 않는 코드입니다."
                case .groupLimitExceeded: "이미 인원이 꽉 찬 그룹이에요."
                }
            }
        }
        
        let entrySource: ModyGroupEntrySource
        let showSignUpDoneContents: Bool
        let showsBackButton: Bool
        var inviteCode: String = ""
        var isLoading: Bool = false
        var joinError: JoinError?
        var alertCase: AlertCase?
        var alertState = AlertFeature.State()
        
        var isParticipateButtonEnabled: Bool {
            inviteCode.count == GroupInviteLink.inviteCodeLength && !isLoading
        }
        
        var isInviteCodeValid: Bool? {
            guard joinError != nil else { return nil }
            return false
        }
        
        public init(
            entrySource: ModyGroupEntrySource,
            showSignUpDoneContents: Bool,
            showsBackButton: Bool,
            inviteCode: String = ""
        ) {
            self.entrySource = entrySource
            self.showSignUpDoneContents = showSignUpDoneContents
            self.showsBackButton = showsBackButton
            self.inviteCode = inviteCode
        }
    }
    
    public enum Action: BindableAction {
        case binding(BindingAction<State>)
        case alertAction(AlertFeature.Action)
        case showAlert(State.AlertCase)
        case onAppear
        case backButtonTapped
        case participateButtonTapped
        case createButtonTapped
        case joinGroupSuccessfully
        case joinGroupFailure(NetworkError, code: String)
    }
    
    public init(
        groupUseCase: GroupUseCaseProtocol,
        analyticsUseCase: AnalyticsUseCaseProtocol
    ) {
        self.groupUseCase = groupUseCase
        self.analyticsUseCase = analyticsUseCase
    }
    
    public var body: some ReducerOf<Self> {
        BindingReducer()
            .onChange(of: \.inviteCode) { oldValue, newValue in
                Reduce { state, _ in
                    guard oldValue != newValue else { return .none }
                    state.joinError = nil
                    return .none
                }
            }

        Scope(state: \.alertState, action: \.alertAction) {
            AlertFeature()
        }
        
        Reduce { state, action in
            switch action {
            case .binding:
                return .none
            case .onAppear:
                let entrySource = state.entrySource
                return .run { _ in
                    analyticsUseCase.log(ModyGroupGoogleAnalyticsEvent.groupJoinScreenView(entrySource: entrySource))
                }
            case .alertAction(.dismiss):
                state.alertCase = nil
                return .none
            case .alertAction:
                return .none
            case let .showAlert(alertCase):
                state.isLoading = false
                state.alertCase = alertCase
                return .send(.alertAction(.present))
            case .participateButtonTapped:
                guard state.isParticipateButtonEnabled else { return .none }
                let inviteCode = state.inviteCode
                state.isLoading = true
                
                return .run { send in
                    do {
                        try await groupUseCase.joinGroup(code: inviteCode)
                        await send(.joinGroupSuccessfully)
                    } catch let error as NetworkError {
                        await send(.joinGroupFailure(error, code: inviteCode))
                    } catch {
                        await send(.joinGroupFailure(.unknown, code: inviteCode))
                    }
                }
            case .joinGroupSuccessfully:
                state.isLoading = false
                let entrySource = state.entrySource
                return .run { _ in
                    analyticsUseCase.log(
                        ModyGroupAnalyticsEvent.membershipSucceeded(action: "join")
                    )
                    analyticsUseCase.log(ModyGroupGoogleAnalyticsEvent.groupJoined(entrySource: entrySource))
                }
            case let .joinGroupFailure(error, code):
                state.isLoading = false
                let logJoinFailure = logJoinFailure(error, entrySource: state.entrySource)
                guard state.inviteCode == code else { return logJoinFailure }
                
                guard case let .serverError(code, _, fallback) = error else {
                    return .merge(logJoinFailure, .send(.showAlert(.error(error))))
                }
                
                switch code {
                case ServerErrorCode.group301.code:
                    state.joinError = .notFound
                    return logJoinFailure
                case ServerErrorCode.group304.code:
                    // 입력창 오류 표시와 함께 새 그룹을 만들라는 모달을 띄웁니다.
                    state.joinError = .groupLimitExceeded
                    return .merge(logJoinFailure, .send(.showAlert(.groupLimitExceeded)))
                default:
                    return .merge(logJoinFailure, .send(.showAlert(.error(fallback))))
                }                
            case .backButtonTapped:
                return .none
            case .createButtonTapped:
                let entrySource = state.entrySource
                return .run { _ in
                    analyticsUseCase.log(ModyGroupGoogleAnalyticsEvent.groupCreateClicked(entrySource: entrySource))
                }
            }
        }
    }
}

private extension GroupParticipateFeature {
    func logJoinFailure(
        _ error: NetworkError,
        entrySource: ModyGroupEntrySource
    ) -> Effect<Action> {
        let reason: ModyGroupGoogleAnalyticsEvent.JoinFailReason
        switch error {
        case .serverError(ServerErrorCode.group301.code, _, _):
            reason = .invalidCode
        case .serverError(ServerErrorCode.group304.code, _, _):
            reason = .groupFull
        default:
            reason = .error
        }

        return .run { _ in
            analyticsUseCase.log(
                ModyGroupGoogleAnalyticsEvent.groupJoinFailed(reason: reason, entrySource: entrySource)
            )
        }
    }
}
