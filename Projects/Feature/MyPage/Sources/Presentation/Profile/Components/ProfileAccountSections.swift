//
//  ProfileAccountSections.swift
//  MyPage
//
//  Created by 김동준 on 7/19/26.
//

import DesignSystem
import SwiftUI

struct ProfileAccountSections: View {
    private let onLogout: () -> Void
    private let onDeleteAccount: () -> Void

    init(
        onLogout: @escaping () -> Void,
        onDeleteAccount: @escaping () -> Void
    ) {
        self.onLogout = onLogout
        self.onDeleteAccount = onDeleteAccount
    }

    var body: some View {
        VStack(spacing: 0) {
            MMenuRow("로그아웃", hasArrow: false, action: onLogout)

            MMenuRow(
                "탈퇴하기",
                color: .systemError,
                hasArrow: false,
                hasDivider: false,
                action: onDeleteAccount
            )
        }
    }
}
