//
//  GroupsListComponents.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI

struct ActionCard: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.md) {
                ZStack {
                    Circle()
                        .fill(AppColors.white)

                    Image(systemName: systemImage)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(AppColors.textDark)
                }
                .frame(width: AppSizes.iconButton, height: AppSizes.iconButton)

                Text(title)
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.textPrimary)

                Spacer()
            }
            .padding(.horizontal, AppSpacing.xl)
            .padding(.vertical, AppSpacing.xl)
            .background(AppColors.surface)
            .clipShape(
                RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
            )
        }
        .buttonStyle(.plain)
    }
}

struct GroupListCard: View {
    let group: CSGroup
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.md) {
                avatar

                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                    Text(group.name)
                        .font(AppTypography.body)
                        .foregroundStyle(AppColors.textPrimary)
                        .lineLimit(1)

                    Text("\(group.members.count) участника")
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.textTertiary)
                }

                Spacer()
            }
            .padding(.horizontal, AppSpacing.xl)
            .padding(.vertical, AppSpacing.xl)
            .background(AppColors.surface)
            .clipShape(
                RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
            )
        }
        .buttonStyle(.plain)
    }

    private var avatar: some View {
        ZStack {
            if let data = group.photoData,
               let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Circle()
                    .fill(AppColors.accentPink)

                Text(group.name.first.map { String($0).uppercased() } ?? "Г")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(AppColors.textDark)
            }
        }
        .frame(width: AppSizes.iconButton, height: AppSizes.iconButton)
        .clipShape(Circle())
    }
}

struct UndoDeleteGroupBar: View {
    let secondsLeft: Int
    let onUndo: () -> Void

    var body: some View {
        HStack {
            Text("Вернуть группу?")
                .font(AppTypography.body)
                .foregroundStyle(AppColors.textPrimary)

            Spacer()

            Button(action: onUndo) {
                Text("Вернуть (\(secondsLeft))")
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.accentCyan)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, AppSpacing.xl)
        .frame(height: 76)
        .background(AppColors.surface)
        .clipShape(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
        )
    }
}
