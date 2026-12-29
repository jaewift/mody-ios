//
//  MTitleSection.swift
//  DesignSystem
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI

/// 화면 상단의 큰 제목과 설명입니다.
public struct MTitleSection<Description: View>: View {
    private let title: String
    private let description: Description

    public init(
        _ title: String,
        @ViewBuilder description: () -> Description
    ) {
        self.title = title
        self.description = description()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MText(
                title,
                style: .h2,
                color: .gray10,
                lineLimit: 2,
                alignment: .leading
            )

            description
        }
        .greedyWidth(.leading)
    }
}

public extension MTitleSection where Description == EmptyView {
    init(_ title: String) {
        self.init(title) { EmptyView() }
    }
}

public extension MTitleSection where Description == MText {
    init(_ title: String, description: String) {
        self.init(title) {
            MText(
                description,
                style: .b7,
                color: .gray6,
                lineLimit: 2,
                alignment: .leading
            )
        }
    }
}
