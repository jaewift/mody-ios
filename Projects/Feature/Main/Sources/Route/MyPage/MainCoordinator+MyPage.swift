//
//  MainCoordinator+MyPage.swift
//  Main
//
//  Created by 김동준 on 6/30/26
//

import MyPageInterface
import CommonDomain
import FeedInterface

@MainActor
extension MainCoordinator: MyPageRouter {
    public func route(from route: MyPageRoute) {
        switch route {
        case let .routeToProfile(profileImageURL, defaultAvatar):
            let viewController = myPageBuilder.makeProfileViewController(
                profileImageURL: profileImageURL,
                defaultAvatar: defaultAvatar,
                router: self,
                outputHandler: self
            )
            navigationController.pushViewController(viewController, animated: true)
        case .routeToNotificationSettings:
            let viewController = myPageBuilder.makeNotificationSettingsViewController(router: self)
            navigationController.pushViewController(viewController, animated: true)
        case .routeToGroupSettings:
            let viewController = myPageBuilder.makeGroupSettingsViewController(
                router: self,
                outputHandler: self
            )
            navigationController.pushViewController(viewController, animated: true)
        case .routeToHealthDataSettings:
            let viewController = myPageBuilder.makeHealthDataSettingsViewController(router: self)
            navigationController.pushViewController(viewController, animated: true)
        case .routeToNotices:
            let viewController = myPageBuilder.makeNoticeListViewController(router: self)
            navigationController.pushViewController(viewController, animated: true)
        }
    }
}

@MainActor
extension MainCoordinator: MyPageOutputHandler {
    public func handle(output: MyPageOutput) {
        switch output {
        case .weightRecordStarted:
            mainContainerViewController?.setLoading(true)
        case .weightRecordSucceeded:
            mainContainerViewController?.showAlert(
                configuration: MainAlertConfiguration(
                    title: "기록 완료",
                    contents: "체중 기록이 완료되었어요."
                )
            )
        case let .weightRecordFailed(error),
             let .targetWeightUpdateFailed(error),
             let .feedbackSendFailed(error):
            showMyPageErrorAlert(error)
        case .profileUpdated:
            myPageInputHandler?.handle(input: .profileUpdated)
            feedInputHandler?.handle(input: .profileUpdated)
        case .groupUpdated:
            feedInputHandler?.handle(input: .refreshGroups)
        case .targetWeightUpdateStarted, .feedbackSendStarted:
            mainContainerViewController?.setLoading(true)
        case .targetWeightUpdateSucceeded:
            // 바뀐 목표 체중이 화면에 바로 보이므로 로딩만 닫습니다.
            mainContainerViewController?.setLoading(false)
        case .feedbackSendSucceeded:
            mainContainerViewController?.showAlert(
                configuration: MainAlertConfiguration(
                    title: "의견 보내기 완료",
                    contents: "소중한 의견 감사해요!"
                )
            )
        }
    }
}

@MainActor
extension MainCoordinator: MyPageNoticeRouter {
    public func route(from route: MyPageNoticeRoute) {
        switch route {
        case .back:
            navigationController.popViewController(animated: true)
        case let .routeToNoticeDetail(noticeId):
            let viewController = myPageBuilder.makeNoticeDetailViewController(
                noticeId: noticeId,
                router: self
            )
            navigationController.pushViewController(viewController, animated: true)
        }
    }
}

private extension MainCoordinator {
    func showMyPageErrorAlert(_ error: NetworkError) {
        let title: String
        let contents: String
        if case let .serverError(_, _, fallback) = error {
            title = fallback.title
            contents = fallback.message
        } else {
            title = error.title
            contents = error.message
        }

        mainContainerViewController?.showAlert(
            configuration: MainAlertConfiguration(
                title: title,
                contents: contents
            )
        )
    }
}
