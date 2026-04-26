//
//  AddExpenseAmountStepView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI

struct AddExpenseAmountStepView: View {
    @ObservedObject var viewModel: AddExpenseViewModel

    let onCurrencyTap: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            amountBlock
                .padding(.top, AppSpacing.massive)

            payerBlock
                .padding(.top, AppSpacing.huge + AppSpacing.xs)

            Spacer(minLength: AppSpacing.xxl)

            ExpenseKeypadView(
                rows: viewModel.rows,
                onTap: viewModel.handle
            )
            .padding(.bottom, AppSpacing.lg)
        }
    }

    // MARK: - Amount

    private var amountBlock: some View {
        HStack(alignment: .lastTextBaseline, spacing: AppSpacing.xs) {
            Text(viewModel.amountText)
                .font(.system(size: 96, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.45)

            Button(action: onCurrencyTap) {
                HStack(spacing: AppSpacing.xxs) {
                    Text(viewModel.currency)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .bold))
                }
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary.opacity(0.8))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Payer

    private var payerBlock: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text(viewModel.modeTitle)
                .font(AppTypography.title)
                .foregroundStyle(AppColors.textPrimary)

            ExpenseMemberRowView(
                members: viewModel.members,
                mode: .payer,
                isSelected: { member in
                    viewModel.isPayerSelected(member)
                },
                onTap: { member in
                    viewModel.selectPayer(member)
                }
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
