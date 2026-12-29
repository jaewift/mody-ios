//
//  UIViewController+Overlay.swift
//  Base
//
//  Created by Jaewift on 12/29/26.
//

import UIKit

public extension UIViewController {
    /// 부모 화면에서 자신과 자신의 뷰를 떼어냅니다.
    func detachFromParent() {
        willMove(toParent: nil)
        view.removeFromSuperview()
        removeFromParent()
    }

    /// 자신의 뷰를 보이거나 숨기고, 보일 때는 형제 뷰보다 앞으로 가져옵니다.
    func setOverlayVisible(_ isVisible: Bool) {
        view.isHidden = !isVisible

        if isVisible {
            view.superview?.bringSubviewToFront(view)
        }
    }
}
