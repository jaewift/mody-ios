//
//  FeedChatEndpoint.swift
//  Feed
//
//  Created by Jaewift on 11/11/26.
//

import CoreNetworkInterface

enum FeedChatEndpoint {
    /// 기록 상세 조회입니다. 해당 기록이 올라온 날의 그룹 기록 목록을 페이지로 돌려줍니다.
    static func getRecordDetail(
        groupId: Int,
        recordId: Int,
        cursor: Int?,
        size: Int
    ) -> CoreNetworkEndpoint {
        var queryParameters = ["size": String(size)]

        if let cursor {
            queryParameters["cursor"] = String(cursor)
        }

        return CoreNetworkEndpoint(
            path: "api/v1/groups/\(groupId)/records/\(recordId)",
            method: .GET,
            queryParameters: queryParameters
        )
    }

    static func getComments(
        groupId: Int,
        recordId: Int,
        cursor: Int?,
        size: Int
    ) -> CoreNetworkEndpoint {
        var queryParameters = ["size": String(size)]

        if let cursor {
            queryParameters["cursor"] = String(cursor)
        }

        return CoreNetworkEndpoint(
            path: "api/v1/groups/\(groupId)/records/\(recordId)/comments",
            method: .GET,
            queryParameters: queryParameters
        )
    }

    static func postComment(
        groupId: Int,
        recordId: Int,
        body: FeedCommentCreateBody
    ) -> CoreNetworkEndpoint {
        CoreNetworkEndpoint(
            path: "api/v1/groups/\(groupId)/records/\(recordId)/comments",
            method: .POST,
            bodyParameters: body
        )
    }

    static func deleteComment(
        groupId: Int,
        recordId: Int,
        commentId: Int
    ) -> CoreNetworkEndpoint {
        CoreNetworkEndpoint(
            path: "api/v1/groups/\(groupId)/records/\(recordId)/comments/\(commentId)",
            method: .DELETE
        )
    }

    static func reportComment(
        groupId: Int,
        recordId: Int,
        commentId: Int
    ) -> CoreNetworkEndpoint {
        CoreNetworkEndpoint(
            path: "api/v1/groups/\(groupId)/records/\(recordId)/comments/\(commentId)/report",
            method: .POST
        )
    }
}
