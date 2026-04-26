//
//  AddExpensePercentStepView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI

struct AddExpensePercentStepView: View {
    @ObservedObject var viewModel: AddExpenseViewModel

    let onBack: () -> Void
    let onCreate: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    ExpenseBackButton(action: onBack)
                        .padding(.top, AppSpacing.md)
                        .padding(.horizontal, AppSpacing.sm)

                    Text("Поделить долями")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)
                        .padding(.top, AppSpacing.md)
                        .padding(.horizontal, AppSpacing.sm)

                    percentRows
                        .padding(.top, AppSpacing.xxl)
                        .padding(.horizontal, AppSpacing.sm)
                        .padding(.bottom, 100)
                }
            }

            ExpensePrimaryButton(
                title: "Добавить трату",
                isEnabled: viewModel.isPercentSplitValid,
                action: onCreate
            )
            .padding(.horizontal, AppSpacing.sm)
            .padding(.bottom, AppSpacing.xxl)
        }
    }

    private var percentRows: some View {
        VStack(spacing: AppSpacing.xxl) {
            ForEach(Array(viewModel.members.enumerated()), id: \.element.id) { _, member in
                HStack(spacing: AppSpacing.lg) {
                    VStack(spacing: AppSpacing.xs) {
                        GroupMemberAvatarView(
                            title: member.name,
                            hex: member.accentHex
                        )

                        Text(member.nameInstrumental)
                            .font(AppTypography.caption)
                            .foregroundStyle(AppColors.textPrimary)
                    }
                    .frame(width: 82)

                    HStack(spacing: AppSpacing.xs) {
                        TextField(
                            "0",
                            text: Binding(
                                get: {
                                    viewModel.percentValues[member.id] ?? ""
                                },
                                set: { newValue in
                                    let filtered = newValue
                                        .filter { $0.isNumber || $0 == "." || $0 == "," }
                                        .replacingOccurrences(of: ",", with: ".")

                                    viewModel.percentValues[member.id] = filtered
                                }
                            )
                        )
                        .keyboardType(.decimalPad)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)

                        Text("%")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)
                    }
                    .padding(.horizontal, AppSpacing.xl)
                    .frame(maxWidth: .infinity)
                    .frame(height: 76)
                    .background(AppColors.surfaceSecondary)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 34, style: .continuous)
                    )
                }
            }
        }
    }
}
