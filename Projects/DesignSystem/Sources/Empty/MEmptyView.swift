//
//  MEmptyView.swift
//  DesignSystem
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI

/// 보여줄 내용이 없을 때 이미지, 안내 문구, 선택적인 동작 버튼을 보여줍니다.
public struct MEmptyView: View {
    public struct Action {
        let title: String
        let perform: () -> Void

        public init(_ title: String, perform: @escaping () -> Void) {
            self.title = title
            self.perform = perform
        }
    }

    private let image: Image
    private let imageSize: CGSize?
    private let imageSpacing: CGFloat
    private let title: String
    private let description: String
    private let action: Action?

    /// - Parameter imageSize: 지정하지 않으면 이미지 원본 크기로 보여줍니다.
    public init(
        image: Image,
        imageSize: CGSize? = nil,
        imageSpacing: CGFloat = 24,
        title: String,
        description: String,
        action: Action? = nil
    ) {
        self.image = image
        self.imageSize = imageSize
        self.imageSpacing = imageSpacing
        self.title = title
        self.description = description
        self.action = action
    }

    public var body: some View {
        VStack(spacing: 0) {
            sizedImage
                .padding(.bottom, imageSpacing)

            VStack(spacing: 4) {
                MText(title, style: .b3, color: .gray10)
                MText(description, style: .b7, color: .gray6)
            }

            if let action {
                MSmallButton(action.title, size: .medium, action: action.perform)
                    .padding(.top, 24)
            }
        }
    }
}

private extension MEmptyView {
    @ViewBuilder
    var sizedImage: some View {
        if let imageSize {
            image
                .resizable()
                .scaledToFit()
                .frame(width: imageSize.width, height: imageSize.height)
        } else {
            image
        }
    }
}
