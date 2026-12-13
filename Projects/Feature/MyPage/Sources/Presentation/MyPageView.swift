//
//  MyPageView.swift
//  MyPage
//
//  Created by 김동준 on 6/30/26
//

import ComposableArchitecture
import CoreModyImageInterface
import DesignSystem
import SwiftUI

public struct MyPageView: View {
    @Environment(\.openURL) private var openURL
    @Bindable private var store: StoreOf<MyPageFeature>
    private let imageLoader: RemoteImageLoading

    public init(
        store: StoreOf<MyPageFeature>,
        imageLoader: RemoteImageLoading
    ) {
        self.store = store
        self.imageLoader = imageLoader
    }

    public var body: some View {
        myPageBody
            .background(Color.systemWhite)
            .onAppear { store.send(.onAppear) }
            .sheet(
                item: $store.scope(\.weightRecordSheet, action: \.weightRecordSheet)
            ) { store in
                WeightRecordView(store: store)
            }
            .sheet(
                item: $store.scope(\.targetWeightSheet, action: \.targetWeightSheet)
            ) { store in
                TargetWeightView(store: store)
            }
            .sheet(
                item: $store.scope(\.feedbackSheet, action: \.feedbackSheet)
            ) { store in
                FeedbackView(store: store)
            }
    }
}

private extension MyPageView {
    private var myPageBody: some View {
        ScrollView {
            VStack(spacing: 0) {
                ProfileSection(
                    imageURL: store.profileImageURL,
                    defaultAvatar: store.defaultAvatar,
                    userInfo: store.isProfileRefreshing ? nil : store.userInfo,
                    imageLoader: imageLoader
                ) {
                    store.send(.profileEditButtonTapped)
                }
                .padding(.top, 28)
                .padding(.horizontal, 24)

                WeightSection(
                    weightRecord: store.weightRecord,
                    onRecordButtonTapped: { store.send(.weightRecordButtonTapped) },
                    onTargetWeightButtonTapped: { store.send(.targetWeightButtonTapped) }
                )
                .padding(.top, 28)
                .padding(.horizontal, 24)

                Color.gray1
                    .frame(height: 6)
                    .padding(.top, 20)

                settingsSection
                    .padding(.bottom, 16)
            }
        }
        .scrollIndicators(.hidden)
    }
}

private extension MyPageView {
    var settingsSection: some View {
        VStack(spacing: 0) {
            settingsRow(
                title: "알림 설정",
                action: { store.send(.notificationSettingsButtonTapped) },
                hasDivider: true
            )

            settingsRow(
                title: "그룹 설정",
                action: { store.send(.groupSettingsButtonTapped) },
                hasDivider: true
            )

            settingsRow(
                title: "문의 및 약관 확인",
                action: { openSupportAndTermsURL() },
                hasDivider: true
            )

            settingsRow(
                title: "건강 데이터 연동 설정",
                action: { store.send(.healthDataSettingsButtonTapped) },
                hasDivider: true
            )

            settingsRow(
                title: "공지사항",
                action: { store.send(.noticeButtonTapped) },
                hasDivider: true
            )

            settingsRow(
                title: "모디에 의견 남기기",
                action: { store.send(.feedbackButtonTapped) },
                hasDivider: false
            )
        }
    }

    func settingsRow(
        title: String,
        action: @escaping () -> Void,
        hasDivider: Bool
    ) -> some View {
        Button {
            action()
        } label: {
            HStack(spacing: 0) {
                MText(
                    title,
                    style: .b4,
                    color: .gray9,
                    alignment: .leading
                )

                Spacer()

                Image.icRightArrow
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(Color.gray4)
                    .frame(width: 24, height: 24)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 20)
            .overlay(alignment: .bottom) {
                if hasDivider {
                    Rectangle()
                        .fill(Color.gray1)
                        .frame(height: 1)
                }
            }
            .contentShape(Rectangle())
        }
    }

    func openSupportAndTermsURL() {
        guard let url = URL(string: "https://mody-support.vercel.app/") else {
            return
        }

        openURL(url)
    }
}
