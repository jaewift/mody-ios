//
//  UISheetPresentationController+Style.swift
//  Base
//
//  Created by Jaewift on 12/29/26.
//

import UIKit

public extension UISheetPresentationController {
    /// UIKit에서 띄우는 바텀시트의 높이, 핸들, 모서리를 공통 스타일로 맞춥니다.
    func applySheetStyle(
        identifier: String,
        height: @escaping (UISheetPresentationControllerDetentResolutionContext) -> CGFloat
    ) {
        detents = [
            .custom(identifier: .init(identifier)) { context in
                height(context)
            }
        ]
        prefersGrabberVisible = true
        preferredCornerRadius = SheetStyle.cornerRadius
    }
}
