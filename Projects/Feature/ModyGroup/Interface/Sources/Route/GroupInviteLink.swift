//
//  GroupInviteLink.swift
//  ModyGroupInterface
//
//  Created by Jaewift on 12/13/26.
//

import Foundation

/// 카카오톡 초대 메시지의 앱 실행 링크(`kakao{앱키}://kakaolink?inviteCode=…`)에서 초대 코드를 꺼냅니다.
public enum GroupInviteLink {
    private static let kakaoLinkHost = "kakaolink"
    private static let inviteCodeQueryName = "inviteCode"
    private static let inviteCodeLength = 8

    /// 초대 링크가 아니거나 코드 형식(영문·숫자 8자리)이 맞지 않으면 nil입니다.
    public static func inviteCode(from url: URL) -> String? {
        guard url.host == kakaoLinkHost,
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return nil
        }

        let namedCode = components.queryItems?
            .first { $0.name == inviteCodeQueryName }?
            .value
        // 실행 파라미터가 키 없이 코드만 담겨 오는 경우도 받습니다.
        let bareCode = components.queryItems?.count == 1 ? components.query : nil

        return [namedCode, bareCode]
            .compactMap { $0 }
            .first(where: isValidInviteCode)
    }

    private static func isValidInviteCode(_ code: String) -> Bool {
        code.count == inviteCodeLength
            && code.unicodeScalars.allSatisfy { CharacterSet.alphanumerics.contains($0) && $0.isASCII }
    }
}
