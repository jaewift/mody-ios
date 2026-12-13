//
//  MainCoordinator+Notification.swift
//  Main
//
//  Created by 김동준 on 7/24/26.
//

import ChallengeInterface
import FeedInterface

@MainActor
extension MainCoordinator {
    func showNotification() {
        let viewController = notificationBuilder.makeNotificationViewController { [weak self] route in
            self?.route(from: route)
        }
        navigationController.pushViewController(viewController, animated: true)
    }
    
    func route(from route: NotificationRoute) {
        switch route {
        case .back:
            navigationController.popViewController(animated: true)
        case .feed:
            popNotification { [weak self] in
                self?.mainContainerViewController?.selectTab(.feed)
            }
        case .challenge:
            popNotification { [weak self] in
                self?.challengeInputHandler?.handle(input: .challengeDetailRequested)
                self?.mainContainerViewController?.selectTab(.challenge)
            }
        case let .record(recordType):
            popNotification { [weak self] in
                self?.route(from: FeedRoute.routeToRecord(recordType))
            }
        case let .recordDetail(groupId, recordId, date):
            popNotification { [weak self] in
                self?.pushRecordDetail(groupId: groupId, recordId: recordId, date: date)
            }
        }
    }

    /// 푸시를 눌렀을 때 호출됩니다. 어느 화면에 있든 모달을 닫고 메인으로 돌아간 뒤 상세를 엽니다.
    /// 알림함·채팅 화면 위에 같은 화면이 계속 쌓이지 않게 하기 위함입니다.
    public func showRecordDetail(groupId: Int, recordId: Int, date: String?) {
        let openDetail = { [weak self] in
            guard let self else { return }
            self.navigationController.popToRootViewController(animated: false)
            self.pushRecordDetail(groupId: groupId, recordId: recordId, date: date)
        }

        guard navigationController.presentedViewController != nil else {
            openDetail()
            return
        }
        navigationController.dismiss(animated: false, completion: openDetail)
    }

    private func pushRecordDetail(groupId: Int, recordId: Int, date: String?) {
        // date가 없는 예전 링크는 기록 상세 조회 API로 그날 피드를 받아옵니다.
        let viewController = feedBuilder.makeFeedChatViewController(
            router: self,
            groupId: groupId,
            date: date,
            recordId: recordId,
            outputHandler: self
        )
        navigationController.pushViewController(viewController, animated: true)
    }

    private func popNotification(completion: @escaping () -> Void) {
        navigationController.popViewController(animated: true)

        guard let transitionCoordinator = navigationController.transitionCoordinator else {
            completion()
            return
        }

        transitionCoordinator.animate(alongsideTransition: nil) { context in
            guard !context.isCancelled else { return }
            completion()
        }
    }
}
