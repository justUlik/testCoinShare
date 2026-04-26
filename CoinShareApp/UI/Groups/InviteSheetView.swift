//
//  InviteSheetView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import SwiftUI
import UIKit

struct InviteSheetView: View {
    let inviteLink: String
    let inviteCode: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            grabber

            Text("Ссылка для приглашения")
                .font(AppTypography.title)
                .foregroundStyle(AppColors.textPrimary)
                .padding(.top, AppSpacing.xxl)
                .padding(.horizontal, AppSpacing.xl)

            CopyFieldRow(value: inviteLink)
                .padding(.top, AppSpacing.xl)
                .padding(.horizontal, AppSpacing.xl)

            Text("Код")
                .font(AppTypography.title)
                .foregroundStyle(AppColors.textPrimary)
                .padding(.top, AppSpacing.xxl)
                .padding(.horizontal, AppSpacing.xl)

            CopyFieldRow(value: inviteCode)
                .padding(.top, AppSpacing.xl)
                .padding(.horizontal, AppSpacing.xl)

            Spacer(minLength: 0)
        }
        .padding(.bottom, AppSpacing.xxxl)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(AppColors.surface)
        .clipShape(
            RoundedRectangle(cornerRadius: AppRadius.xxl, style: .continuous)
        )
        .ignoresSafeArea(edges: .bottom)
    }

    private var grabber: some View {
        RoundedRectangle(cornerRadius: 2.5, style: .continuous)
            .fill(AppColors.white.opacity(0.65))
            .frame(width: 44, height: AppSizes.bottomSheetGrabberHeight)
            .frame(maxWidth: .infinity)
            .padding(.top, AppSpacing.xs)
    }
}

private struct CopyFieldRow: View {
    let value: String

    @State private var didCopy = false

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            Text(value)
                .font(AppTypography.body)
                .foregroundStyle(AppColors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Spacer(minLength: AppSpacing.sm)

            Button {
                UIPasteboard.general.string = value
                didCopy = true

                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    didCopy = false
                }
            } label: {
                Image(systemName: didCopy ? "checkmark" : "doc.on.doc")
                    .font(.system(size: 26, weight: .regular))
                    .foregroundStyle(AppColors.textPrimary)
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, AppSpacing.lg)
        .frame(height: 88)
        .background(AppColors.white.opacity(0.04))
        .clipShape(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
        )
    }
}