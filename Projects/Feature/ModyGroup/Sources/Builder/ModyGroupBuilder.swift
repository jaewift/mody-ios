//
//  ModyGroupBuilder.swift
//  ModyGroup
//
//  Created by 김동준 on 6/26/26
//

import UIKit
import SwiftUI
import Base
import ModyGroupInterface
import ComposableArchitecture

public struct ModyGroupBuilder: ModyGroupBuildable {
    private let makeModyGroupRootFeature: (ModyGroupRouter, ModyGroupOutputHandler?) -> ModyGroupRootFeature
    private let makeGroupManagementFeature: (GroupManagementRouter, ModyGroupOutputHandler?) -> GroupManagementFeature

    public init(
        makeModyGroupRootFeature: @escaping (ModyGroupRouter, ModyGroupOutputHandler?) -> ModyGroupRootFeature,
        makeGroupManagementFeature: @escaping (GroupManagementRouter, ModyGroupOutputHandler?) -> GroupManagementFeature
    ) {
        self.makeModyGroupRootFeature = makeModyGroupRootFeature
        self.makeGroupManagementFeature = makeGroupManagementFeature
    }

    @MainActor
    public func makeGroupManagementViewController(
        router: GroupManagementRouter,
        outputHandler: ModyGroupOutputHandler?
    ) -> UIViewController {
        let view = GroupManagementView(
            store: .init(initialState: GroupManagementFeature.State()) {
                makeGroupManagementFeature(router, outputHandler)
            }
        )

        return UIHostingController(rootView: view)
    }

    @MainActor
    public func makeModyGroupViewController(
        entryPoint: ModyGroupEntryPoint,
        entrySource: ModyGroupEntrySource,
        showSignUpDoneContents: Bool,
        initialScreen: ModyGroupInitialScreen,
        router: ModyGroupRouter,
        outputHandler: ModyGroupOutputHandler?
    ) -> UIViewController {
        let view = ModyGroupRootView(
            store: .init(
                initialState: .init(
                    entryPoint: entryPoint,
                    entrySource: entrySource,
                    showSignUpDoneContents: showSignUpDoneContents,
                    initialScreen: initialScreen
                )
            ) {
                makeModyGroupRootFeature(router, outputHandler)
            }
        )

        let viewController = UIHostingController(rootView: view)
        viewController.isSwipeBackEnabled = false
        return viewController
    }
}
