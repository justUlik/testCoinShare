//
//  SplashView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            AppColors.background
                .ignoresSafeArea()

            VStack(spacing: AppSpacing.xxl) {
                Image("SplashIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: AppSizes.splashLogo, height: AppSizes.splashLogo)
                    .clipShape(
                        RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                    )

                Text("CoinShare")
                    .font(AppTypography.title)
                    .foregroundStyle(AppColors.textPrimary)
            }
        }
    }
}
