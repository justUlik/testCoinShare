//
//  AddExpenseComponents.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI

enum ExpenseMemberSelectionMode {
    case payer
    case participants
}

struct ExpenseGrabberButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                .fill(AppColors.white)
                .frame(
                    width: AppSizes.bottomSheetGrabberWidth,
                    height: AppSizes.bottomSheetGrabberHeight
                )
                .padding(.vertical, AppSpacing.sm)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct ExpenseBackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.xs) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 22, weight: .semibold))

                Text("Назад")
                    .font(AppTypography.body)
            }
            .foregroundStyle(AppColors.textPrimary)
        }
        .buttonStyle(.plain)
    }
}

struct ExpensePrimaryButton: View {
    let title: String
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppTypography.body)
                .foregroundStyle(AppColors.textDark)
                .frame(maxWidth: .infinity)
                .frame(height: AppSizes.primaryButtonHeight)
                .background(AppColors.white)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.45)
    }
}

struct ExpenseMemberAvatarView: View {
    let member: GroupMember
    let size: CGFloat
    var isSelected: Bool = false

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(hex: member.accentHex))

            Circle()
                .stroke(AppColors.white, lineWidth: isSelected ? 3 : 0)

            Text(member.initial)
                .font(.system(size: size * 0.38, weight: .bold))
                .foregroundStyle(AppColors.textDark)
        }
        .frame(width: size, height: size)
    }
}

struct ExpenseMemberRowView: View {
    let members: [GroupMember]
    let mode: ExpenseMemberSelectionMode
    let isSelected: (GroupMember) -> Bool
    let onTap: (GroupMember) -> Void

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            ForEach(members, id: \.id) { member in
                Button {
                    onTap(member)
                } label: {
                    VStack(spacing: AppSpacing.xs) {
                        ExpenseMemberAvatarView(
                            member: member,
                            size: AppSizes.avatarLarge,
                            isSelected: isSelected(member)
                        )

                        Text(member.nameInstrumental)
                            .font(AppTypography.caption)
                            .foregroundStyle(AppColors.textSecondary)
                            .lineLimit(1)
                    }
                    .frame(width: 72)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct ExpenseKeypadView: View {
    let rows: [[KeypadItem]]
    let onTap: (KeypadItem) -> Void

    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: AppSpacing.sm) {
                    ForEach(row, id: \.self) { item in
                        Button {
                            onTap(item)
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                                    .fill(item.isPrimary ? AppColors.white : AppColors.surfaceSecondary)

                                if let title = item.title {
                                    Text(title)
                                        .font(.system(size: 30, weight: .medium))
                                        .foregroundStyle(
                                            item.isPrimary
                                            ? AppColors.textDark
                                            : AppColors.textPrimary
                                        )
                                }

                                if let icon = item.icon {
                                    Image(systemName: icon)
                                        .font(.system(size: 28, weight: .semibold))
                                        .foregroundStyle(AppColors.textDark)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: AppSizes.keypadButtonHeight)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

extension View {
    func expenseTextFieldStyle() -> some View {
        self
            .font(AppTypography.body)
            .foregroundStyle(AppColors.textPrimary)
            .tint(AppColors.textPrimary)
            .padding(.horizontal, AppSpacing.xl)
            .frame(height: 68)
            .background(AppColors.surfaceSecondary)
            .clipShape(
                RoundedRectangle(cornerRadius: 34, style: .continuous)
            )
    }
}
