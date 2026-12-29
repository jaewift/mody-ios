//
//  ChallengeWeeklyProofItem.swift
//  Challenge
//
//  Created by 김동준 on 8/13/26.
//

import Base
import CommonDomain
import CoreModyImageInterface
import DesignSystem
import Foundation
import SwiftUI
import Util

struct ChallengeWeeklyProofItem: View {
    private let proof: WeeklyChallengeImageInfo
    private let itemSize: CGFloat
    private let imageLoader: RemoteImageLoading

    init(
        proof: WeeklyChallengeImageInfo,
        itemSize: CGFloat,
        imageLoader: RemoteImageLoading
    ) {
        self.proof = proof
        self.itemSize = itemSize
        self.imageLoader = imageLoader
    }

    var body: some View {
        proofContents
            .frame(width: itemSize, height: itemSize)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

private extension ChallengeWeeklyProofItem {
    var proofContents: some View {
        ZStack(alignment: .topLeading) {
            ChallengeWeeklyProofImage(
                proof: proof,
                size: CGSize(width: itemSize, height: itemSize),
                imageLoader: imageLoader
            )

            HStack(spacing: 4) {
                RemoteAvatarView(
                    imageURL: URL(remoteImageString: proof.profileImageUrl),
                    defaultAvatar: .assigned(toMemberID: proof.memberId),
                    width: 30,
                    height: 30,
                    imageLoader: imageLoader
                )

                MText(
                    proof.nickname,
                    style: .c2,
                    color: .systemWhite
                )
            }
            .padding(.leading, 16)
            .padding(.top, 16)
        }
    }
}
