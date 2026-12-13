//
//  FeedInterface.swift
//  FeedInterface
//
//  Created by 김동준 on 6/30/26
//

import UIKit

public protocol FeedBuildable {
    @MainActor
    func makeFeedViewController(
        router: FeedRouter,
        outputHandler: FeedOutputHandler
    ) -> UIViewController

    @MainActor
    func makeFeedRecordViewController(
        router: FeedRecordRouter,
        recordType: FeedRecordType,
        outputHandler: FeedRecordOutputHandler
    ) -> UIViewController

    /// - Parameter date: 기록이 올라온 날짜(yyyy-MM-dd)입니다. 모르면 nil을 넘기면 기록 상세 조회로 대신합니다.
    @MainActor
    func makeFeedChatViewController(
        router: FeedChatRouter,
        groupId: Int,
        date: String?,
        recordId: Int,
        outputHandler: FeedChatOutputHandler
    ) -> UIViewController
}
