//
//  ModyGroupInterface.swift
//  ModyGroupInterface
//
//  Created by 김동준 on 6/26/26
//

import UIKit

public protocol ModyGroupBuildable {
    @MainActor
    func makeModyGroupViewController(
        entryPoint: ModyGroupEntryPoint,
        entrySource: ModyGroupEntrySource,
        showSignUpDoneContents: Bool,
        initialScreen: ModyGroupInitialScreen,
        router: ModyGroupRouter,
        outputHandler: ModyGroupOutputHandler?
    ) -> UIViewController

    @MainActor
    func makeGroupManagementViewController(
        router: GroupManagementRouter,
        outputHandler: ModyGroupOutputHandler?
    ) -> UIViewController
}
