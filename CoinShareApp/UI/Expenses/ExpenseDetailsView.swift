//
//  ExpenseDetailsView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI

struct ExpenseDetailsView: View {
    let expense: Expense
    let group: CSGroup
    let onClose: () -> Void

    var onEdit: () -> Void = {}
    var onDelete: () -> Void = {}

    private var payer: GroupMember? {
        group.members.first { $0.id == expense.paidBy }
    }

    var body: some View {
        ZStack(alignment: .top) {
            AppColors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ExpenseGrabberButton(action: onClose)
                    .padding(.top, AppSpacing.xs)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                        headerBlock
                            .padding(.top, AppSpacing.xxl)

                        splitBlock

                        additionalBlock

                        actionsBlock
                    }
                    .padding(.horizontal, AppSpacing.xl)
                    .padding(.bottom, AppSpacing.xxxl)
                }
            }
        }
    }

    // MARK: - Header

    private var headerBlock: some View {
        VStack(spacing: AppSpacing.xxl) {
            amountBlock

            HStack {
                Text("Оплачено")
                    .font(AppTypography.title)
                    .foregroundStyle(AppColors.textPrimary)

                Spacer()

                if let payer {
                    HStack(spacing: AppSpacing.xs) {
                        payerAvatar(payer)

                        Text(payer.nameInstrumental)
                            .font(AppTypography.caption)
                            .foregroundStyle(AppColors.textPrimary)
                    }
                }
            }
        }
    }

    private var amountBlock: some View {
        HStack(alignment: .lastTextBaseline, spacing: AppSpacing.xs) {
            Text(formattedAmount(expense.amount))
                .font(.system(size: 72, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.45)

            Text(expense.currency)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary.opacity(0.8))
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private func payerAvatar(_ member: GroupMember) -> some View {
        ZStack {
            Circle()
                .fill(Color(hex: member.accentHex))

            Text(member.initial)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(AppColors.textDark)
        }
        .frame(width: AppSizes.avatarSmall, height: AppSizes.avatarSmall)
    }

    // MARK: - Split

    private var splitBlock: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text(splitTitle)
                .font(AppTypography.title)
                .foregroundStyle(AppColors.textPrimary)

            VStack(spacing: AppSpacing.lg) {
                ForEach(participantRows, id: \.member.id) { row in
                    HStack(spacing: AppSpacing.md) {
                        VStack(spacing: AppSpacing.xs) {
                            GroupMemberAvatarView(
                                title: row.member.name,
                                hex: row.member.accentHex
                            )

                            Text(row.member.name)
                                .font(AppTypography.caption)
                                .foregroundStyle(AppColors.textPrimary)
                        }
                        .frame(width: 56)

                        Text(row.text)
                            .font(AppTypography.caption)
                            .foregroundStyle(AppColors.textPrimary)
                            .padding(.horizontal, AppSpacing.lg)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .frame(height: 60)
                            .background(AppColors.surfaceSecondary)
                            .clipShape(
                                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                            )
                    }
                }
            }
        }
    }

    private var splitTitle: String {
        switch expense.splitMethod {
        case .equal:
            return "Поделили поровну"
        case .custom:
            return "Поделили долями"
        }
    }

    private var participantRows: [(member: GroupMember, text: String)] {
        expense.participants.compactMap { participant -> (member: GroupMember, text: String)? in
            guard let member = group.members.first(where: { $0.id == participant.memberID }) else {
                return nil
            }

            let amount = formattedAmount(participant.share)

            if expense.splitMethod == .custom {
                let percent = percentText(for: participant.share)
                return (member, "\(percent)  •  \(amount) \(expense.currencySymbol)")
            }

            return (member, "\(amount) \(expense.currencySymbol)")
        }
    }

    private func percentText(for share: Decimal) -> String {
        guard expense.amount > 0 else { return "0%" }

        let percent = share / expense.amount * 100
        return "\(formattedAmount(percent))%"
    }

    // MARK: - Additional

    private var additionalBlock: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("Дополнительно")
                .font(AppTypography.title)
                .foregroundStyle(AppColors.textPrimary)

            VStack(spacing: AppSpacing.md) {
                infoRow(expense.title)

                if !expense.note.isEmpty {
                    infoRow(expense.note)
                }

                if !expense.photoItems.isEmpty {
                    photoPreview
                }
            }
        }
    }

    private func infoRow(_ text: String) -> some View {
        Text(text)
            .font(AppTypography.caption)
            .foregroundStyle(AppColors.textPrimary.opacity(0.85))
            .padding(.horizontal, AppSpacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 56)
            .background(AppColors.surfaceSecondary)
            .clipShape(
                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
            )
    }

    private var photoPreview: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppSpacing.xs) {
                ForEach(Array(expense.photoItems.enumerated()), id: \.offset) { _, data in
                    if let image = Image(data: data) {
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 64, height: 64)
                            .clipShape(
                                RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                            )
                    }
                }
            }
        }
    }

    // MARK: - Actions

    private var actionsBlock: some View {
        HStack(spacing: AppSpacing.md) {
            Button(action: onEdit) {
                Text("Редактировать")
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

    // MARK: - Format

    private func formattedAmount(_ value: Decimal) -> String {
        let number = NSDecimalNumber(decimal: value)

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        formatter.maximumFractionDigits = 0

        return formatter.string(from: number) ?? "\(number)"
    }
}

private extension Expense {
    var currencySymbol: String {
        switch currency {
        case "RUB":
            return "₽"
        case "USD":
            return "$"
        case "EUR":
            return "€"
        default:
            return currency
        }
    }
}
