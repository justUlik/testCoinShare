//
//  PrimaryCapsuleButton.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import SwiftUI

struct PrimaryCapsuleButton: View {
    let title: String
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppTypography.body)
                .foregroundStyle(isEnabled ? AppColors.textDark : AppColors.black.opacity(0.35))
                .frame(maxWidth: .infinity)
                .frame(height: AppSizes.largeButtonHeight)
                .background(isEnabled ? AppColors.white : AppColors.white.opacity(0.38))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
}