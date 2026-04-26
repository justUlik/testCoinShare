//
//  ExpenseDetailsOverlayView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import SwiftUI

struct ExpenseDetailsOverlayView: View {
    let expense: Expense
    let group: CSGroup
    let onClose: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            AppColors.overlay
                .ignoresSafeArea()
                .onTapGesture {
                    onClose()
                }

            ExpenseDetailsView(
                expense: expense,
                group: group,
                onClose: onClose
            )
            .frame(maxWidth: .infinity)
            .frame(height: AppSizes.bottomSheetHeight)
            .background(AppColors.background)
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: AppRadius.xxl,
                    topTrailingRadius: AppRadius.xxl
                )
            )
            .ignoresSafeArea(edges: .bottom)
        }
    }
}