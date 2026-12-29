//
//  FeedRecordViewController+Alert.swift
//  Feed
//
//  Created by 김동준 on 7/25/26.
//

import Base
import Foundation
import DesignSystem
import SwiftUI
import CommonDomain

extension FeedRecordViewController {
    func configureRecordLoadingView() {
        let hostingController = addHostedView(MLoadingOverlayView(), to: view)
        hostingController.setOverlayVisible(false)
        recordLoadingHostingController = hostingController
    }
    
    func setRecordLoadingVisible(_ isVisible: Bool) {
        recordLoadingHostingController?.setOverlayVisible(isVisible)
    }
    
    func setRecordFailureAlert(_ error: NetworkError?) {
        guard let error else {
            dismissRecordFailureAlert()
            return
        }

        guard recordFailureAlertHostingController == nil else { return }

        let displayError = error.displayError

        let alertView = MAlertView(
            title: displayError.title,
            contents: displayError.message,
            trailingButton: MAlertButton("확인") { [weak self] in
                self?.reactor?.action.onNext(.didDismissRecordFailureAlert)
            },
            onDismiss: { [weak self] in
                self?.reactor?.action.onNext(.didDismissRecordFailureAlert)
            }
        )
        recordFailureAlertHostingController = addHostedView(alertView, to: view)
    }

    func dismissRecordFailureAlert() {
        recordFailureAlertHostingController?.detachFromParent()
        recordFailureAlertHostingController = nil
    }
}
