//
//  NoticeDetailView.swift
//  MyPage
//
//  Created by Jaewift on 12/13/26.
//

import Base
import ComposableArchitecture
import DesignSystem
import SwiftUI

public struct NoticeDetailView: View {
    private let store: StoreOf<NoticeDetailFeature>

    public init(store: StoreOf<NoticeDetailFeature>) {
        self.store = store
    }

    public var body: some View {
        VStack(spacing: 0) {
            MNavigationBar(
                title: "공지사항",
                onBackTap: { store.send(.backButtonTapped) }
            )

            if let notice = store.notice {
                noticeContent(notice)
            } else {
                Spacer()
            }
        }
        .background(Color.systemWhite)
        .onAppear { store.send(.onAppear) }
        .mLoading(isPresent: store.isLoading)
        .mAlert(store.scope(state: \.alertState, action: \.alertAction)) {
            errorAlertView
        }
    }

    @ViewBuilder
    private var errorAlertView: some View {
        if let error = store.error {
            CommonErrorAlertView(error) {
                store.send(.alertAction(.dismiss))
            }
        }
    }
}

private extension NoticeDetailView {
    func noticeContent(_ notice: NoticeDetail) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    MText(
                        notice.title,
                        style: .b3,
                        color: .gray10,
                        lineLimit: nil,
                        alignment: .leading
                    )

                    MText(
                        notice.publishedDate,
                        style: .c2,
                        color: .gray5,
                        alignment: .leading
                    )
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 20)

                Rectangle()
                    .fill(Color.gray1)
                    .frame(height: 1)

                MText(
                    notice.content,
                    style: .b7,
                    color: .gray8,
                    lineLimit: nil,
                    alignment: .leading
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.vertical, 28)
            }
        }
        .scrollIndicators(.hidden)
    }
}
