//
//  MPhotoSourceSheetView.swift
//  DesignSystem
//
//  Created by 김동준 on 7/26/26.
//

import SwiftUI

public struct MPhotoSourceSheetView: View {
    /// 하단 안전 영역을 포함한 시트 높이입니다.
    public static let sheetHeight: CGFloat = 200

    private let onCameraTap: () -> Void
    private let onGalleryTap: () -> Void

    public init(
        onCameraTap: @escaping () -> Void,
        onGalleryTap: @escaping () -> Void
    ) {
        self.onCameraTap = onCameraTap
        self.onGalleryTap = onGalleryTap
    }

    public var body: some View {
        VStack(spacing: 4) {
            sourceButton(
                title: "사진 촬영하기",
                image: .icCamera,
                action: onCameraTap
            )

            MDivider()
                .padding(.horizontal, 24)

            sourceButton(
                title: "갤러리에서 선택하기",
                image: .icGallery,
                action: onGalleryTap
            )

            Spacer()
        }
        .padding(.top, 38)
        .background(Color.systemWhite)
        .ignoresSafeArea(.container, edges: .bottom)
    }
}

private extension MPhotoSourceSheetView {
    func sourceButton(
        title: String,
        image: Image,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                image
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(Color.gray10)
                    .frame(width: 24, height: 24)

                MText(
                    title,
                    style: .b4,
                    color: .gray10,
                    alignment: .leading
                )

                Spacer()
            }
            .vPadding(12)
            .hPadding(24)
        }
    }
}
