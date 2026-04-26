//
//  ProfileBadge.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI

struct ProfileBadge: View {
    let letter: String
    var photoData: Data?

    var body: some View {
        ZStack {
            if let photoData,
               let image = Image(data: photoData) {
                image
                    .resizable()
                    .scaledToFill()
            } else {
                Circle()
                    .fill(AppColors.accentGreen)

                Text(letter.uppercased())
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(AppColors.textDark)
            }
        }
        .frame(width: AppSizes.avatarMedium, height: AppSizes.avatarMedium)
        .clipShape(Circle())
    }
}
