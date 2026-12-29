//
//  DefaultAvatar.swift
//  CommonDomain
//
//  Created by 김동준 on 7/16/26.
//

public enum DefaultAvatar: CaseIterable, Equatable, Sendable {
    case poutBlack
    case poutLight
    case smileBlack
    case smileLight
    case surpriseBlack
    case surpriseLight

    public static func random() -> Self {
        allCases.randomElement() ?? .poutBlack
    }

    /// 프로필 이미지가 없는 멤버에게 항상 같은 기본 아바타를 배정합니다.
    public static func assigned(toMemberID memberID: Int) -> Self {
        allCases[Int(memberID.magnitude % UInt(allCases.count))]
    }
}
