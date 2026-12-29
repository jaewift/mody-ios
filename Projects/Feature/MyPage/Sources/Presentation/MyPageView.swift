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

                MDivider(thickness: MDivider.sectionThickness)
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
            MMenuRow("알림 설정") {
                store.send(.notificationSettingsButtonTapped)
            }

            MMenuRow("그룹 관리") {
                store.send(.groupSettingsButtonTapped)
            }

            MMenuRow("문의 및 약관 확인") {
                openSupportAndTermsURL()
            }

            MMenuRow("건강 데이터 연동 설정") {
                store.send(.healthDataSettingsButtonTapped)
            }

            MMenuRow("공지사항") {
                store.send(.noticeButtonTapped)
            }

            MMenuRow("모디에 의견 남기기", hasDivider: false) {
                store.send(.feedbackButtonTapped)
            }
        }
    }

    func openSupportAndTermsURL() {
        guard let url = URL(string: "https://mody-support.vercel.app/") else {
            return
        }

        openURL(url)
    }
}
