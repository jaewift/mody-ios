//
//  FeedRecordCardContentView.swift
//  Feed
//
//  Created by Jaewift on 11/11/26.
//

import CoreModyImageInterface
import DesignSystem
import SnapKit
import UIKit

/// 기록 사진 위에 시간·메뉴(운동) 정보를 겹쳐 보여주는 카드입니다.
/// 피드 목록과 채팅 화면 상단 슬라이드에서 함께 사용합니다.
final class FeedRecordCardContentView: UIView {
    private enum Metric {
        static let actionIconSize: CGFloat = 24
        static let actionIconInset: CGFloat = 16
        static let actionIconSpacing: CGFloat = 8
    }

    private let recordImageView = FeedRecordCardImageView()
    private let infoStackView = UIStackView()
    private let firstTitleLabel = MUILabel(style: .c2, color: .gray1, alignment: .left)
    private let firstValueLabel = MUILabel(style: .b1, color: .systemWhite, alignment: .left)
    private let secondTitleLabel = MUILabel(style: .c2, color: .gray1, alignment: .left)
    private let secondValueLabel = MUILabel(style: .b2, color: .systemWhite, alignment: .left)
    private let detailIconImageView = FeedRecordCardContentView.makeActionIconImageView(.icRightArrow)
    private let commentIconImageView = FeedRecordCardContentView.makeActionIconImageView(.icComment)

    /// 카드 탭으로 상세(채팅)에 진입할 수 있음을 알리는 아이콘 노출 여부입니다.
    /// 아이콘은 탭을 받지 않으며, 탭은 카드를 감싼 셀이 처리합니다.
    var showsActionIcons: Bool = false {
        didSet {
            detailIconImageView.isHidden = !showsActionIcons
            commentIconImageView.isHidden = !showsActionIcons
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func prepareForReuse() {
        recordImageView.prepareForReuse()
    }

    func configure(
        _ viewState: FeedRecordCardContentViewState,
        imageLoader: RemoteImageLoading
    ) {
        recordImageView.configureRecord(
            urlString: viewState.imageUrl,
            cropRegion: viewState.imageCropRegion,
            cornerRadius: 16,
            imageLoader: imageLoader
        )
        firstTitleLabel.text = viewState.firstInfoTitle
        firstValueLabel.text = viewState.firstInfoValue
        secondTitleLabel.text = viewState.secondInfoTitle
        secondValueLabel.text = viewState.secondInfoValue
    }
}

private extension FeedRecordCardContentView {
    func setupUI() {
        layer.cornerRadius = 16
        clipsToBounds = true

        infoStackView.axis = .vertical
        infoStackView.spacing = 8

        detailIconImageView.isHidden = !showsActionIcons
        commentIconImageView.isHidden = !showsActionIcons
    }

    func setupLayout() {
        addSubview(recordImageView)
        addSubview(infoStackView)
        addSubview(detailIconImageView)
        addSubview(commentIconImageView)

        infoStackView.addArrangedSubview(
            makeInfoStack(titleLabel: firstTitleLabel, valueLabel: firstValueLabel)
        )
        infoStackView.addArrangedSubview(
            makeInfoStack(titleLabel: secondTitleLabel, valueLabel: secondValueLabel)
        )

        recordImageView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }

        infoStackView.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(20)
            $0.trailing.lessThanOrEqualTo(commentIconImageView.snp.leading).offset(-Metric.actionIconSpacing)
            $0.bottom.equalToSuperview().offset(-16)
        }

        detailIconImageView.snp.makeConstraints {
            $0.top.trailing.equalToSuperview().inset(Metric.actionIconInset)
            $0.size.equalTo(Metric.actionIconSize)
        }

        commentIconImageView.snp.makeConstraints {
            $0.bottom.trailing.equalToSuperview().inset(Metric.actionIconInset)
            $0.size.equalTo(Metric.actionIconSize)
        }
    }

    func makeInfoStack(titleLabel: UILabel, valueLabel: UILabel) -> UIStackView {
        let stackView = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stackView.axis = .vertical
        stackView.spacing = 0
        stackView.alignment = .leading
        return stackView
    }

    static func makeActionIconImageView(_ image: UIImage) -> UIImageView {
        let imageView = UIImageView(image: image.withRenderingMode(.alwaysTemplate))
        imageView.tintColor = .systemWhite
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = false
        return imageView
    }
}
