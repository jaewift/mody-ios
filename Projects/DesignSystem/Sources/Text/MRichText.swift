//
//  MRichText.swift
//  DesignSystem
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI

/// 글꼴과 색이 다른 글자 조각을 한 문장으로 이어 보여줍니다.
public struct MRichText: View {
    public struct Segment {
        let text: String
        let style: ModyTypography
        let color: Color

        public init(_ text: String, style: ModyTypography, color: Color) {
            self.text = text
            self.style = style
            self.color = color
        }
    }

    private let segments: [Segment]

    public init(_ segments: Segment...) {
        self.segments = segments
    }

    public var body: some View {
        segments.reduce(Text(verbatim: "")) { result, segment in
            result
                + Text(verbatim: segment.text)
                .font(segment.style.token.swiftUIFont)
                .foregroundStyle(segment.color)
        }
    }
}
