//
//  GroupDetailsComponents.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI

struct GroupMemberAvatarView: View {
    let title: String
    let hex: String

    private var letter: String {
        title.first.map { String($0).uppercased() } ?? "У"
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(hex: hex))

            Text(letter)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(AppColors.textDark)
        }
        .frame(width: 56, height: 56)
    }
}

struct GroupAddMemberAvatarView: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color(hex: "#EEEEEE"))

                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(AppColors.textDark)
            }
            .frame(width: 56, height: 56)
        }
        .buttonStyle(.plain)
    }
}

struct GroupAmountCardView: View {
    let common: GroupAmountBlock
    let personal: GroupAmountBlock

    var body: some View {
        HStack(spacing: 0) {
            amountColumn(
                common,
                leadingPadding: AppSpacing.xxl,
                trailingPadding: AppSpacing.xxl + AppSpacing.lg
            )

            Rectangle()
                .fill(AppColors.divider)
                .frame(width: 1)
                .padding(.vertical, AppSpacing.lg)

            amountColumn(
                personal,
                leadingPadding: AppSpacing.xxl + AppSpacing.lg,
                trailingPadding: AppSpacing.xxl
            )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.xxl)
        .background(AppColors.surface)
        .clipShape(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
        )
    }

    private func amountColumn(
        _ block: GroupAmountBlock,
        leadingPadding: CGFloat,
        trailingPadding: CGFloat
    ) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text(block.title)
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textTertiary)

            ForEach(block.rows, id: \.self) { row in
                Text(row)
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.textPrimary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, leadingPadding)
        .padding(.trailing, trailingPadding)
    }
}

struct GroupTabSwitcherView: View {
    let selectedTab: GroupDetailsViewModel.Tab
    let onSelect: (GroupDetailsViewModel.Tab) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppSpacing.xl) {
                tabButton("История операций", tab: .history)
                tabButton("Статистика", tab: .statistics)
            }
        }
        .scrollClipDisabled()
    }

    private func tabButton(
        _ title: String,
        tab: GroupDetailsViewModel.Tab
    ) -> some View {
        Button {
            onSelect(tab)
        } label: {
            Text(title)
                .font(AppTypography.title)
                .foregroundStyle(
                    selectedTab == tab
                    ? AppColors.textPrimary
                    : AppColors.textPrimary.opacity(0.55)
                )
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
        }
        .buttonStyle(.plain)
    }
}

struct HistorySectionCardView: View {
    let section: ExpenseHistorySection
    let onTap: (ExpenseHistoryItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xl) {
            header

            VStack(spacing: AppSpacing.lg) {
                ForEach(section.items) { item in
                    Button {
                        onTap(item)
                    } label: {
                        historyRow(item)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(AppSpacing.lg)
        .background(AppColors.surface)
        .clipShape(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
        )
    }

    private var header: some View {
        HStack {
            Text(section.title)
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textTertiary)

            Spacer()

            if let topAmount = section.items.first?.amount {
                Text(topAmount)
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.textTertiary)
            }
        }
    }

    private func historyRow(_ item: ExpenseHistoryItem) -> some View {
        HStack(spacing: AppSpacing.md) {
            ZStack {
                Circle()
                    .fill(AppColors.white.opacity(0.1))

                Image(systemName: item.icon)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundStyle(iconColor(for: item.category))
            }
            .frame(width: 56, height: 56)

            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text(item.title)
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.textPrimary)
                    .lineLimit(1)

                Text(item.subtitle)
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.textTertiary)
            }

            Spacer(minLength: AppSpacing.sm)

            Text(item.amount)
                .font(AppTypography.body)
                .foregroundStyle(AppColors.textPrimary)
                .lineLimit(1)
        }
    }

    private func iconColor(for category: ExpenseCategory) -> Color {
        switch category {
        case .food:
            return AppColors.accentGreen
        case .transport:
            return AppColors.accentCyan
        case .coffee:
            return AppColors.accentYellow
        case .housing:
            return AppColors.accentPink
        case .other:
            return AppColors.accentPink
        }
    }
}

struct StatisticsCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xl) {
            Text(title)
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textTertiary)

            content()
        }
        .padding(AppSpacing.lg)
        .background(AppColors.surface)
        .clipShape(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
        )
    }
}

struct BalanceRowView: View {
    let row: GroupBalanceRow

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            GroupMemberAvatarView(
                title: row.memberName,
                hex: "#98E05A"
            )

            Text(row.memberName)
                .font(AppTypography.body)
                .foregroundStyle(AppColors.textPrimary)

            Spacer()

            Text(row.amount)
                .font(AppTypography.body)
                .foregroundStyle(row.isPositive ? AppColors.positive : AppColors.negative)
        }
    }
}

struct SpenderRowView: View {
    let row: GroupSpenderRow

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            GroupMemberAvatarView(
                title: row.memberName,
                hex: "#98E05A"
            )

            Text(row.memberName)
                .font(AppTypography.body)
                .foregroundStyle(AppColors.textPrimary)

            Spacer()

            Text(row.amount)
                .font(AppTypography.body)
                .foregroundStyle(AppColors.textPrimary)
        }
    }
}

struct SettlementRowView: View {
    let step: SettlementStep
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            Button(action: onToggle) {
                Circle()
                    .fill(
                        step.isCompleted
                        ? AppColors.accentGreen
                        : AppColors.white.opacity(0.14)
                    )
                    .overlay {
                        if step.isCompleted {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(AppColors.textDark)
                        }
                    }
                    .frame(width: AppSizes.avatarSmall, height: AppSizes.avatarSmall)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text(step.title)
                    .font(AppTypography.body)
                    .foregroundStyle(
                        step.isCompleted
                        ? AppColors.textPrimary.opacity(0.45)
                        : AppColors.textPrimary
                    )
                    .strikethrough(step.isCompleted)

                Text(step.subtitle)
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.textTertiary)
            }

            Spacer()

            Text(step.amount)
                .font(AppTypography.body)
                .foregroundStyle(
                    step.isCompleted
                    ? AppColors.textPrimary.opacity(0.45)
                    : AppColors.textPrimary
                )
                .strikethrough(step.isCompleted)
        }
    }
}

struct AddExpenseFloatingButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.xs) {
                Image(systemName: "plus")
                    .font(.system(size: 18, weight: .bold))

                Text("Добавить трату")
                    .font(AppTypography.body)
            }
            .foregroundStyle(AppColors.textDark)
            .padding(.horizontal, AppSpacing.lg)
            .frame(height: AppSizes.primaryButtonHeight)
            .background(AppColors.white)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
