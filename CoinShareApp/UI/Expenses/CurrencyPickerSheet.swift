//
//  CurrencyPickerSheet.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI

struct CurrencyPickerSheet: View {
    let currencies: [AddExpenseViewModel.CurrencyItem]
    let selectedCurrency: String
    let onSelect: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            grabber

            Text("Валюта")
                .font(AppTypography.title)
                .foregroundStyle(AppColors.textPrimary)
                .padding(.top, AppSpacing.xl)
                .padding(.horizontal, AppSpacing.xxl)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    ForEach(currencies) { item in
                        Button {
                            onSelect(item.id)
                        } label: {
                            HStack(spacing: AppSpacing.sm) {
                                Circle()
                                    .fill(
                                        selectedCurrency == item.id
                                        ? AppColors.accentGreen
                                        : AppColors.white.opacity(0.14)
                                    )
                                    .frame(width: AppSpacing.lg, height: AppSpacing.lg)

                                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                                    Text(item.title)
                                        .font(AppTypography.body)
                                        .foregroundStyle(AppColors.textPrimary)

                                    Text(item.subtitle)
                                        .font(AppTypography.caption)
                                        .foregroundStyle(AppColors.textTertiary)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, AppSpacing.xxl)
                .padding(.horizontal, AppSpacing.xxl)
                .padding(.bottom, AppSpacing.xxxl)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.surface)
    }

    private var grabber: some View {
        RoundedRectangle(cornerRadius: 2.5, style: .continuous)
            .fill(AppColors.white.opacity(0.7))
            .frame(width: 52, height: AppSizes.bottomSheetGrabberHeight)
            .frame(maxWidth: .infinity)
            .padding(.top, AppSpacing.sm)
    }
}
