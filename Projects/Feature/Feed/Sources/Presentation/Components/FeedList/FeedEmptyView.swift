//
//  FeedEmptyView.swift
//  Feed
//
//  Created by 김동준 on 7/21/26
//

import DesignSystem
import SnapKit
import SwiftUI
import UIKit

final class FeedEmptyView: UIView {
    var onNudgeTap: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private extension FeedEmptyView {
    func setupUI() {
        backgroundColor = .systemWhite

        let contentView = UIHostingConfiguration {
            MEmptyView(
                image: .imgFeedEmpty,
                title: "오늘 피드를 올린 분이 없어요",
                description: "콕찌르기를 통해 알려주세요!",
                action: .init("콕 찌르기 하러 가기") { [weak self] in
                    self?.onNudgeTap?()
                }
            )
            .greedyFrame()
        }
        .margins(.all, 0)
        .makeContentView()

        addSubview(contentView)
        contentView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }
}
