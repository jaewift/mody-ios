//
//  MainCoordinator+.swift
//  Main
//
//  Created by 김동준 on 7/6/26.
//

import ModyGroupInterface

@MainActor
extension MainCoordinator {
    func showGroupParticipate() {
        showModyGroup(entrySource: .feed, initialScreen: .participate())
    }

    func showGroupCreate(needBackButton: Bool) {
        showModyGroup(
            entrySource: .feed,
            initialScreen: .create(needBackButton: needBackButton)
        )
    }

    func showModyGroup(
        entryPoint: ModyGroupEntryPoint = .main,
        entrySource: ModyGroupEntrySource,
        initialScreen: ModyGroupInitialScreen
    ) {
        let viewController = modyGroupBuilder.makeModyGroupViewController(
            entryPoint: entryPoint,
            entrySource: entrySource,
            showSignUpDoneContents: false,
            initialScreen: initialScreen,
            router: self,
            outputHandler: self
        )

        navigationController.pushViewController(viewController, animated: true)
    }

    /// 어느 화면에 있든 모달을 닫고 메인으로 돌아간 뒤 코드가 채워진 참여 화면을 엽니다.
    public func showGroupParticipate(inviteCode: String) {
        let openParticipate = { [weak self] in
            guard let self else { return }
            self.navigationController.popToRootViewController(animated: false)
            self.showModyGroup(
                entrySource: .inviteLink,
                initialScreen: .participate(inviteCode: inviteCode)
            )
        }

        guard navigationController.presentedViewController != nil else {
            openParticipate()
            return
        }
        navigationController.dismiss(animated: false, completion: openParticipate)
    }
}
