//
//  FeedChatViewController.swift
//  Feed
//
//  Created by Jaewift on 11/11/26.
//

import Base
import CoreModyImageInterface
import DesignSystem
import ReactorKit
import RxCocoa
import RxSwift
import SwiftUI
import UIKit

public final class FeedChatViewController: UIViewController, ReactorKit.View {
    public var disposeBag = DisposeBag()

    private let chatView = FeedChatView()
    private let imageLoader: RemoteImageLoading
    private var comments: [FeedChatCommentViewState] = []
    /// 댓글 메뉴를 띄운 댓글입니다.
    private var selectedCommentId: Int?

    var alertHostingController: UIHostingController<MAlertView>?
    var loadingHostingController: UIHostingController<MLoadingOverlayView>?

    private lazy var menuDismissTapGestureRecognizer = UITapGestureRecognizer(
        target: self,
        action: #selector(didTapOutsideMenu)
    )

    public init(
        reactor: FeedChatReactor,
        imageLoader: RemoteImageLoading
    ) {
        self.imageLoader = imageLoader
        defer { self.reactor = reactor }
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func loadView() {
        view = chatView
    }

    public override func viewDidLoad() {
        super.viewDidLoad()

        configureCommentTableView()
        addHostedView(FeedChatCommentEmptyView(), to: chatView.commentEmptyContainerView)
        configureMenuDismissGesture()
        configureLoadingView()
        reactor?.action.onNext(.viewDidLoad)
    }

    public func bind(reactor: FeedChatReactor) {
        bindAction(reactor: reactor)
        bindState(reactor: reactor)
    }
}

private extension FeedChatViewController {
    func bindAction(reactor: FeedChatReactor) {
        chatView.headerView.backButton.rx.tap
            .map { FeedChatReactor.Action.didTapBackButton }
            .bind(to: reactor.action)
            .disposed(by: disposeBag)

        chatView.headerView.moreButton.rx.tap
            .bind(with: self) { owner, _ in
                guard owner.chatView.menuView.hasMenus else { return }
                owner.chatView.menuView.isHidden.toggle()
            }
            .disposed(by: disposeBag)

        chatView.menuView.onSelect = { [weak self, weak reactor] menu in
            self?.chatView.menuView.isHidden = true
            reactor?.action.onNext(.didTapRecordMenu(menu))
        }

        // 내 댓글은 삭제, 다른 사람 댓글은 신고 메뉴가 뜹니다.
        chatView.commentMenuView.onSelect = { [weak self, weak reactor] menu in
            guard let self, let commentId = self.selectedCommentId else { return }
            self.hideCommentMenu()
            switch menu {
            case .delete:
                reactor?.action.onNext(.didTapDeleteComment(commentId: commentId))
            case .report:
                reactor?.action.onNext(.didTapReportComment(commentId: commentId))
            }
        }

        chatView.commentTableView.rx.willBeginDragging
            .bind(with: self) { owner, _ in
                owner.hideCommentMenu()
            }
            .disposed(by: disposeBag)

        chatView.carouselView.onPageChange = { [weak self, weak reactor] page in
            self?.chatView.menuView.isHidden = true
            reactor?.action.onNext(.didChangePage(page))
        }

        chatView.emojiBarView.onSelect = { [weak reactor] emoji in
            reactor?.action.onNext(.didTapEmoji(emoji))
        }

        chatView.messageInputView.onTextChange = { [weak reactor] content in
            guard reactor?.currentState.commentText != content else { return }
            reactor?.action.onNext(.didChangeCommentText(content))
        }

        chatView.messageInputView.onSend = { [weak reactor] in
            reactor?.action.onNext(.didTapSendComment)
        }
    }

    func bindState(reactor: FeedChatReactor) {
        reactor.state
            .observe(on: MainScheduler.instance)
            .map { $0.currentRecord.map(FeedChatHeaderViewState.init(record:)) }
            .distinctUntilChanged()
            .bind(with: self) { owner, viewState in
                owner.chatView.headerView.configure(viewState, imageLoader: owner.imageLoader)
                owner.chatView.menuView.configure(menus: viewState?.menus ?? [])
            }
            .disposed(by: disposeBag)

        reactor.state
            .observe(on: MainScheduler.instance)
            .map { FeedChatCarouselViewState(records: $0.records, currentPage: $0.currentPageIndex) }
            .distinctUntilChanged()
            .bind(with: self) { owner, viewState in
                owner.chatView.carouselView.configure(
                    cards: viewState.cards,
                    currentPage: viewState.currentPage,
                    imageLoader: owner.imageLoader
                )
            }
            .disposed(by: disposeBag)

        reactor.state
            .observe(on: MainScheduler.instance)
            .map { $0.displayedComments.map(FeedChatCommentViewState.init(comment:)) }
            .distinctUntilChanged()
            .bind(with: self) { owner, comments in
                owner.updateComments(comments)
            }
            .disposed(by: disposeBag)

        reactor.state
            .observe(on: MainScheduler.instance)
            .compactMap { $0.currentRecord?.recordId }
            .distinctUntilChanged()
            .skip(1)
            .bind(with: self) { owner, _ in
                // 다른 피드로 넘기면 그 피드의 댓글을 처음부터 보여줍니다.
                let tableView = owner.chatView.commentTableView
                tableView.setContentOffset(
                    CGPoint(x: 0, y: -tableView.adjustedContentInset.top),
                    animated: false
                )
            }
            .disposed(by: disposeBag)

        reactor.state
            .observe(on: MainScheduler.instance)
            .map(\.isCommentEmpty)
            .distinctUntilChanged()
            .bind(with: self) { owner, isEmpty in
                owner.chatView.commentEmptyContainerView.isHidden = !isEmpty
            }
            .disposed(by: disposeBag)

        reactor.state
            .observe(on: MainScheduler.instance)
            .map(\.commentText)
            .distinctUntilChanged()
            .bind(with: self) { owner, text in
                let messageInputView = owner.chatView.messageInputView
                guard messageInputView.content != text else { return }
                messageInputView.setContent(text)
            }
            .disposed(by: disposeBag)

        reactor.state
            .observe(on: MainScheduler.instance)
            .map(\.canSendComment)
            .distinctUntilChanged()
            .bind(with: self) { owner, canSend in
                owner.chatView.messageInputView.setSendEnabled(canSend)
            }
            .disposed(by: disposeBag)

        reactor.state
            .observe(on: MainScheduler.instance)
            .map { $0.isInitialLoading || $0.isRecordMenuLoading }
            .distinctUntilChanged()
            .bind(with: self) { owner, isLoading in
                owner.setLoadingVisible(isLoading)
            }
            .disposed(by: disposeBag)

        reactor.state
            .observe(on: MainScheduler.instance)
            .map(\.alert)
            .distinctUntilChanged()
            .bind(with: self) { owner, alert in
                owner.setAlert(alert)
            }
            .disposed(by: disposeBag)
    }

    func configureCommentTableView() {
        chatView.commentTableView.dataSource = self
    }

    func configureMenuDismissGesture() {
        menuDismissTapGestureRecognizer.cancelsTouchesInView = false
        menuDismissTapGestureRecognizer.delegate = self
        view.addGestureRecognizer(menuDismissTapGestureRecognizer)
    }

    func updateComments(_ newComments: [FeedChatCommentViewState]) {
        let oldComments = comments
        comments = newComments
        applyCommentChanges(from: oldComments, to: newComments)
        // 목록이 바뀌면 메뉴가 가리키던 말풍선 위치도 달라지므로 닫습니다.
        hideCommentMenu()

        // 방금 보낸 내 댓글이 추가된 경우에만 마지막 댓글이 보이도록 이동합니다.
        guard newComments.count > oldComments.count,
              newComments.last?.isPending == true else {
            return
        }

        // 전송과 함께 키보드가 내려가면 목록 높이가 바뀌므로, 레이아웃이 끝난 뒤의 높이로 이동합니다.
        let lastIndexPath = IndexPath(row: newComments.count - 1, section: 0)
        DispatchQueue.main.async { [weak self] in
            guard let self, self.comments.count > lastIndexPath.row else { return }
            self.chatView.commentTableView.scrollToRow(at: lastIndexPath, at: .bottom, animated: true)
        }
    }

    /// 목록 전체를 다시 그리면 그리지 않은 댓글의 높이를 다시 추정하면서 스크롤 위치가 튀므로,
    /// 같은 피드의 댓글이 바뀐 경우에는 바뀐 행만 추가·삭제·갱신합니다.
    func applyCommentChanges(
        from oldComments: [FeedChatCommentViewState],
        to newComments: [FeedChatCommentViewState]
    ) {
        let tableView = chatView.commentTableView
        let oldIds = oldComments.map(\.commentId)
        let newIds = newComments.map(\.commentId)

        // 처음 불러오거나 다른 피드로 넘어간 경우에는 목록을 새로 그립니다.
        guard !oldIds.isEmpty, !Set(oldIds).isDisjoint(with: newIds) else {
            tableView.reloadData()
            return
        }

        var deletedIndexPaths: [IndexPath] = []
        var insertedIndexPaths: [IndexPath] = []
        for change in newIds.difference(from: oldIds) {
            switch change {
            case let .remove(offset, _, _):
                deletedIndexPaths.append(IndexPath(row: offset, section: 0))
            case let .insert(offset, _, _):
                insertedIndexPaths.append(IndexPath(row: offset, section: 0))
            }
        }

        let oldCommentsById = Dictionary(oldComments.map { ($0.commentId, $0) }, uniquingKeysWith: { $1 })
        let changedIndexPaths = newComments.indices.compactMap { index -> IndexPath? in
            guard let oldComment = oldCommentsById[newComments[index].commentId],
                  oldComment != newComments[index] else {
                return nil
            }
            return IndexPath(row: index, section: 0)
        }

        UIView.performWithoutAnimation {
            tableView.performBatchUpdates {
                tableView.deleteRows(at: deletedIndexPaths, with: .none)
                tableView.insertRows(at: insertedIndexPaths, with: .none)
            }
            if !changedIndexPaths.isEmpty {
                tableView.reconfigureRows(at: changedIndexPaths)
            }
        }
    }

    func showCommentMenu(for comment: FeedChatCommentViewState, at bubbleView: UIView) {
        chatView.menuView.isHidden = true
        selectedCommentId = comment.commentId
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        chatView.showCommentMenu(at: bubbleView, isMine: comment.isMine)
    }

    func hideCommentMenu() {
        selectedCommentId = nil
        chatView.commentMenuView.isHidden = true
    }

    @objc func didTapOutsideMenu() {
        chatView.menuView.isHidden = true
        hideCommentMenu()
        view.endEditing(true)
    }
}

extension FeedChatViewController: UITableViewDataSource {
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        comments.count
    }

    public func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: FeedChatCommentCell.reuseIdentifier,
            for: indexPath
        ) as? FeedChatCommentCell else {
            return UITableViewCell()
        }

        let comment = comments[indexPath.row]
        cell.configure(comment, imageLoader: imageLoader)
        cell.onLongPress = { [weak self] bubbleView in
            self?.showCommentMenu(for: comment, at: bubbleView)
        }
        return cell
    }
}

extension FeedChatViewController: UIGestureRecognizerDelegate {
    public func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldReceive touch: UITouch
    ) -> Bool {
        guard gestureRecognizer === menuDismissTapGestureRecognizer,
              let touchedView = touch.view else {
            return true
        }

        // 메뉴·입력 영역을 누를 때는 메뉴를 닫거나 키보드를 내리지 않습니다.
        guard !touch.isInKeyboardDismissExcludedView else { return false }

        let menuViews: [UIView] = [
            chatView.menuView,
            chatView.commentMenuView,
            chatView.headerView.moreButton
        ]
        return !menuViews.contains { touchedView.isDescendant(of: $0) }
    }
}
