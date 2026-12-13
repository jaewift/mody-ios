//
//  NoticeListView.swift
//  MyPage
//
//  Created by Jaewift on 12/13/26.
//

import Base
import ComposableArchitecture
import DesignSystem
import SwiftUI

public struct NoticeListView: View {
    private let store: StoreOf<NoticeListFeature>

    public init(store: StoreOf<NoticeListFeature>) {
        self.store = store
    }

    public var body: some View {
        VStack(spacing: 0) {
            MNavigationBar(
                title: "공지사항",
                onBackTap: { store.send(.backButtonTapped) }
            )

            noticeList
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

private extension NoticeListView {
    var noticeList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(store.notices, id: \.noticeId) { notice in
                    noticeRow(notice)
                }

                if store.hasNext {
                    MLoadingIndicatorView()
                        .padding(.vertical, 20)
                        .onAppear { store.send(.loadNextPage) }
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    func noticeRow(_ notice: NoticeSummary) -> some View {
        Button {
            store.send(.noticeTapped(noticeId: notice.noticeId))
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    MText(
                        notice.title,
                        style: .b6,
                        color: .gray9,
                        alignment: .leading
                    )

                    MText(
                        notice.publishedDate,
                        style: .c2,
                        color: .gray5,
                        alignment: .leading
                    )
                }

                Spacer(minLength: 0)

                Image.icRightArrow
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(Color.gray4)
                    .frame(width: 24, height: 24)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 20)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color.gray1)
                    .frame(height: 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
