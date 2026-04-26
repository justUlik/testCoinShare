//
//  TopPillHeader.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI

enum TopPillHeaderAlignment {
    case leading
    case centered
}

struct TopPillHeader<Trailing: View, Leading: View>: View {
    let title: String
    let alignment: TopPillHeaderAlignment
    @ViewBuilder let leading: () -> Leading
    @ViewBuilder let trailing: () -> Trailing

    init(
        title: String,
        alignment: TopPillHeaderAlignment = .leading,
        @ViewBuilder leading: @escaping () -> Leading = { EmptyView() },
        @ViewBuilder trailing: @escaping () -> Trailing = { EmptyView() }
    ) {
        self.title = title
        self.alignment = alignment
        self.leading = leading
        self.trailing = trailing
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous)
                .fill(AppColors.white)
                .ignoresSafeArea(edges: .top)

            content
                .padding(.horizontal, horizontalPadding)
                .padding(.bottom, bottomPadding)
        }
        .frame(height: 92)
    }

    private var horizontalPadding: CGFloat {
        switch alignment {
        case .leading:
            return AppSpacing.xl
        case .centered:
            return AppSpacing.md
        }
    }

    private var bottomPadding: CGFloat {
        switch alignment {
        case .leading:
            return AppSpacing.bodyHeaderBottom
        case .centered:
            return AppSpacing.xxl
        }
    }

    @ViewBuilder
    private var content: some View {
        switch alignment {
        case .leading:
            HStack(spacing: AppSpacing.md) {
                leading()

                Text(title)
                    .font(AppTypography.title)
                    .foregroundStyle(AppColors.textDark)
                    .lineLimit(1)

                Spacer()

                trailing()
            }

        case .centered:
            ZStack {
                Text(title)
                    .font(AppTypography.title)
                    .foregroundStyle(AppColors.textDark)
                    .lineLimit(1)

                HStack {
                    leading()
                    Spacer()
                    trailing()
                }
            }
        }
    }
}
