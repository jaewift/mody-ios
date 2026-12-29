//
//  CameraCaptureView.swift
//  CoreCameraInterface
//
//  Created by Jaewift on 12/29/26.
//

import SwiftUI
import UIKit

/// 카메라 촬영·갤러리 선택 화면을 SwiftUI에서 띄웁니다.
public struct CameraCaptureView: UIViewControllerRepresentable {
    private let source: CameraCaptureSource
    private let cropAspectRatio: CGSize?
    private let cameraCaptureBuilder: CameraCaptureBuildable
    private let onEvent: (CameraCaptureEvent) -> Void
    private let onComplete: (CameraCaptureResult) -> Void
    private let onCancel: () -> Void

    /// - Parameter cropAspectRatio: 지정하면 해당 비율로 자르는 단계를 보여줍니다.
    public init(
        source: CameraCaptureSource,
        cropAspectRatio: CGSize? = nil,
        cameraCaptureBuilder: CameraCaptureBuildable,
        onEvent: @escaping (CameraCaptureEvent) -> Void,
        onComplete: @escaping (CameraCaptureResult) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.source = source
        self.cropAspectRatio = cropAspectRatio
        self.cameraCaptureBuilder = cameraCaptureBuilder
        self.onEvent = onEvent
        self.onComplete = onComplete
        self.onCancel = onCancel
    }

    public func makeUIViewController(context: Context) -> UIViewController {
        cameraCaptureBuilder.makeCameraViewController(
            source: source,
            isCropEnabled: cropAspectRatio != nil,
            cropAspectRatio: cropAspectRatio,
            onEvent: onEvent,
            onComplete: onComplete,
            onCancel: onCancel
        )
    }

    public func updateUIViewController(
        _ uiViewController: UIViewController,
        context: Context
    ) {}
}
