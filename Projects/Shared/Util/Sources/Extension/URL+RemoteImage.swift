//
//  URL+RemoteImage.swift
//  Util
//
//  Created by Jaewift on 12/29/26.
//

import Foundation

public extension URL {
    /// 서버가 내려준 이미지 주소로 URL을 만듭니다.
    /// 앞뒤 공백을 제거하고, 그대로 해석할 수 없는 주소는 인코딩해서 다시 시도합니다.
    init?(remoteImageString: String?) {
        guard let trimmed = remoteImageString?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty else {
            return nil
        }

        let url = URL(string: trimmed)
            ?? trimmed
                .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
                .flatMap(URL.init(string:))
        guard let url else { return nil }

        self = url
    }
}
