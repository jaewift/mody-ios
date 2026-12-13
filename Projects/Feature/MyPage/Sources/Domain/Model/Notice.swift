//
//  Notice.swift
//  MyPage
//
//  Created by Jaewift on 12/13/26.
//

public struct NoticeSummary: Equatable, Sendable {
    public let noticeId: Int
    public let title: String
    /// 화면에 그대로 보여주는 게시일(yyyy.MM.dd)입니다.
    public let publishedDate: String

    public init(noticeId: Int, title: String, publishedDate: String) {
        self.noticeId = noticeId
        self.title = title
        self.publishedDate = publishedDate
    }
}

public struct NoticePage: Equatable, Sendable {
    public let notices: [NoticeSummary]
    public let nextCursor: Int?
    public let hasNext: Bool

    public init(notices: [NoticeSummary], nextCursor: Int?, hasNext: Bool) {
        self.notices = notices
        self.nextCursor = nextCursor
        self.hasNext = hasNext
    }
}

public struct NoticeDetail: Equatable, Sendable {
    public let noticeId: Int
    public let title: String
    public let content: String
    /// 화면에 그대로 보여주는 게시일(yyyy.MM.dd)입니다.
    public let publishedDate: String

    public init(noticeId: Int, title: String, content: String, publishedDate: String) {
        self.noticeId = noticeId
        self.title = title
        self.content = content
        self.publishedDate = publishedDate
    }
}
