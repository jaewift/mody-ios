//
//  NoticeResponse.swift
//  MyPage
//
//  Created by Jaewift on 12/13/26.
//

struct NoticeListResponse: Decodable, Equatable {
    let notices: [NoticeSummaryResponse]?
    let nextCursor: Int?
    let hasNext: Bool?
}

struct NoticeSummaryResponse: Decodable, Equatable {
    let noticeId: Int?
    let title: String?
    let publishedAt: String?
}

struct NoticeDetailResponse: Decodable, Equatable {
    let noticeId: Int?
    let title: String?
    let content: String?
    let publishedAt: String?
}

extension NoticeListResponse {
    func toDomain() -> NoticePage {
        NoticePage(
            notices: (notices ?? []).compactMap { $0.toDomain() },
            nextCursor: nextCursor,
            hasNext: hasNext ?? false
        )
    }
}

private extension NoticeSummaryResponse {
    func toDomain() -> NoticeSummary? {
        guard let noticeId else { return nil }

        return NoticeSummary(
            noticeId: noticeId,
            title: title ?? "",
            publishedDate: NoticeDateFormatter.displayText(from: publishedAt)
        )
    }
}

extension NoticeDetailResponse {
    func toDomain() -> NoticeDetail? {
        guard let noticeId else { return nil }

        return NoticeDetail(
            noticeId: noticeId,
            title: title ?? "",
            content: content ?? "",
            publishedDate: NoticeDateFormatter.displayText(from: publishedAt)
        )
    }
}

/// 서버의 게시 일시(yyyy-MM-ddTHH:mm:ss...)를 화면용 yyyy.MM.dd로 바꿉니다.
enum NoticeDateFormatter {
    private static let datePrefixLength = 10
    private static let datePattern = #"^\d{4}-\d{2}-\d{2}"#

    static func displayText(from publishedAt: String?) -> String {
        guard let publishedAt else { return "" }
        guard publishedAt.range(of: datePattern, options: .regularExpression) != nil else {
            return publishedAt
        }

        return String(publishedAt.prefix(datePrefixLength))
            .replacingOccurrences(of: "-", with: ".")
    }
}
