//
//  AddExpenseRandomStepView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI

struct AddExpenseRandomStepView: View {
    @ObservedObject var viewModel: AddExpenseViewModel

    let onBack: () -> Void
    let onCreate: () -> Void

    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 0) {
                ExpenseBackButton(action: onBack)
                    .padding(.top, AppSpacing.md)
                    .padding(.horizontal, AppSpacing.sm)

                Text("Поделить случайно")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                    .padding(.top, AppSpacing.xxl)
                    .padding(.horizontal, AppSpacing.sm)

                Spacer()

                ExpensePrimaryButton(
                    title: "Добавить трату",
                    action: onCreate
                )
                .padding(.horizontal, AppSpacing.sm)
                .padding(.bottom, AppSpacing.xxl)
            }

            rouletteView
                .padding(.top, 120)
                .padding(.bottom, 120)
        }
    }

    private var rouletteView: some View {
        GeometryReader { geo in
            let centerX = geo.size.width / 2
            let centerY = geo.size.height / 2 + 40
            let radiusX: CGFloat = 170
            let radiusY: CGFloat = 130
            let count = max(viewModel.members.count, 1)

            ZStack {
                ForEach(Array(viewModel.members.enumerated()), id: \.element.id) { index, member in
                    let baseAngle = Double(index) * 180.0 / Double(max(count - 1, 1))
                    let angle = (baseAngle + viewModel.rouletteAngle)
                        .truncatingRemainder(dividingBy: 360)
                    let radians = angle * .pi / 180

                    let x = centerX + cos(radians) * radiusX
                    let y = centerY - abs(sin(radians)) * radiusY

                    let normalized = abs(angle - 90)
                    let isCenter = normalized < 24

                    VStack(spacing: isCenter ? 18 : AppSpacing.xs) {
                        GroupMemberAvatarView(
                            title: member.name,
                            hex: member.accentHex
                        )
                        .scaleEffect(isCenter ? 1.35 : 0.9)

                        Text(member.nameInstrumental)
                            .font(AppTypography.caption)
                            .foregroundStyle(AppColors.textPrimary)
                    }
                    .opacity(isCenter ? 1.0 : 0.85)
                    .position(
                        x: isCenter ? centerX : x,
                        y: isCenter ? centerY : y
                    )
                    .zIndex(isCenter ? 2 : 1)
                    .animation(
                        .spring(response: 0.45, dampingFraction: 0.78),
                        value: viewModel.rouletteAngle
                    )
                }
            }
        }
    }
}
