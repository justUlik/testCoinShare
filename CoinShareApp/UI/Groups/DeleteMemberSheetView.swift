//
//  DeleteMemberSheetView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import SwiftUI

struct DeleteMemberSheetView: View {
    let member: GroupMember
    let onCancel: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            grabber

            avatar
                .padding(.top, AppSpacing.huge)

            Text("Удалить \(member.nameInAccusative)?")
                .font(AppTypography.title)
                .foregroundStyle(AppColors.textPrimary)
                .padding(.top, AppSpacing.xxxl)

            Text("Все ее траты до удаления\nне пропадут")
                .font(AppTypography.body)
                .foregroundStyle(AppColors.textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(AppSpacing.xxs)
                .padding(.top, AppSpacing.md)

            Spacer()

            actions
                .padding(.horizontal, AppSpacing.xl)
                .padding(.bottom, AppSpacing.huge)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.surface)
        .clipShape(
            RoundedRectangle(cornerRadius: AppRadius.xxl, style: .continuous)
        )
        .ignoresSafeArea(edges: .bottom)
    }

    private var grabber: some View {
        RoundedRectangle(cornerRadius: 2.5, style: .continuous)
            .fill(AppColors.white.opacity(0.7))
            .frame(width: 52, height: AppSizes.bottomSheetGrabberHeight)
            .padding(.top, AppSpacing.sm)
    }

    private var avatar: some View {
        ZStack {
            Circle()
                .fill(Color(hex: member.accentHex))

            Text(member.initial)
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(AppColors.textDark)
        }
        .frame(width: AppSizes.avatarXL, height: AppSizes.avatarXL)
    }

    private var actions: some View {
        HStack(spacing: AppSpacing.md) {
            Button(action: onCancel) {
                Text("Оставить")
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.textDark)
                    .frame(maxWidth: .infinity)
                    .frame(height: AppSizes.primaryButtonHeight)
                    .background(AppColors.white)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)

            Button(action: onDelete) {
                Text("Удалить")
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.accentPink)
                    .frame(maxWidth: .infinity)
                    .frame(height: AppSizes.primaryButtonHeight)
                    .background(AppColors.white)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
    }
}