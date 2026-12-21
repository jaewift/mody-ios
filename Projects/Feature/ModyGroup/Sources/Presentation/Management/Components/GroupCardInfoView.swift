//
//  GroupCardInfoView.swift
//  ModyGroup
//
//  Created by Jaewift on 12/21/26.
//

import CommonDomain
import DesignSystem
import SwiftUI

/// 그룹 이름과 그룹코드를 두 줄로 보여줍니다.
struct GroupCardInfoView: View {
    private let group: GroupModel

    init(group: GroupModel) {
        self.group = group
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                MText(
                    group.name,
                    style: .b3,
                    color: .gray10,
                    alignment: .leading
                )

                MText(
                    "그룹",
                    style: .c2,
                    color: .gray5
                )
            }

            MText(
                "그룹코드 \(group.code)",
                style: .c2,
                color: .gray6,
                alignment: .leading
            )
        }
    }
}
