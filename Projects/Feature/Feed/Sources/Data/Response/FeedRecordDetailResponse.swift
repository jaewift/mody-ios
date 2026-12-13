//
//  FeedRecordDetailResponse.swift
//  Feed
//
//  Created by Jaewift on 12/6/26.
//

/// `GET api/v1/groups/{groupId}/records/{recordId}` 응답입니다.
/// 기록 항목은 피드 목록 응답과 같은 형태라 같은 디코딩·변환 규칙을 씁니다.
struct FeedRecordDetailResponse: Decodable, Equatable {
    let totalCount: Int?
    let currentIndex: Int?
    let records: [FeedRecordSummaryResponse]?
    let nextCursor: Int?
    let hasNext: Bool?
}

extension FeedRecordDetailResponse {
    func toDomain() -> FeedRecordPage {
        FeedRecordPage(
            records: (records ?? []).compactMap { $0.toDomain() },
            nextCursor: nextCursor,
            hasNext: hasNext ?? false
        )
    }
}
