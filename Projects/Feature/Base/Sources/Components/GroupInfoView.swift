//
//  GroupInfoView.swift
//  Base
//
//  Created by Jaewift on 12/29/26.
//

import CommonDomain
import DesignSystem
import SwiftUI

/// 그룹 이름 뒤에 '그룹'을 붙여 한 줄로 보여줍니다.
public struct GroupNameView: View {
    private let name: String
    private let color: Color

    public init(name: String, color: Color = .gray10) {
        self.name = name
        self.color = color
    }

    public var body: some View {
        HStack(spacing: 4) {
            MText(name, style: .b3, color: color, alignment: .leading)
            MText("그룹", style: .c2, color: .gray5)
        }
    }
}

/// 그룹 이름과 그룹코드를 두 줄로 보여줍니다.
public struct GroupInfoView: View {
    private let group: GroupModel

    public init(group: GroupModel) {
        self.group = group
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GroupNameView(name: group.name)

            MText(
                "그룹코드 \(group.code)",
                style: .c2,
                color: .gray6,
                alignment: .leading
            )
        }
    }
}
