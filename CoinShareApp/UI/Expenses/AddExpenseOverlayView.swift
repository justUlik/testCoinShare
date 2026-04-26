//
//  AddExpenseOverlayView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import SwiftUI

struct AddExpenseOverlayView: View {
    let group: CSGroup
    let onClose: () -> Void
    let onExpenseCreated: (Expense) -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            AppColors.overlay
                .ignoresSafeArea()
                .onTapGesture {
                    onClose()
                }

            AddExpenseView(
                group: group,
                onClose: onClose,
                onExpenseCreated: onExpenseCreated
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