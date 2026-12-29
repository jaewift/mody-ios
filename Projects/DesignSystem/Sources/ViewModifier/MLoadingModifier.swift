//
//  MLoadingModifier.swift
//  DesignSystem
//
//  Created by 김동준 on 7/2/26
//

import SwiftUI

struct MLoadingModifier: ViewModifier {
    private let isPresent: Bool

    init(isPresent: Bool) {
        self.isPresent = isPresent
    }

    func body(content: Content) -> some View {
        ZStack {
            content

            if isPresent {
                MLoadingOverlayView()
            }
        }
    }
}

public struct MLoadingIndicatorView: View {
    public init() {}

    public var body: some View {
        MLottieView(.modyLoading)
    }
}
