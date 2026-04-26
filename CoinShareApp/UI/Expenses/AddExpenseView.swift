//
//  AddExpenseView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI
import PhotosUI

struct AddExpenseView: View {
    @StateObject private var viewModel: AddExpenseViewModel

    @State private var isCurrencySheetPresented = false
    @State private var pickerItem: PhotosPickerItem?

    let onClose: () -> Void
    let onExpenseCreated: (Expense) -> Void

    init(
        group: CSGroup,
        onClose: @escaping () -> Void = {},
        onExpenseCreated: @escaping (Expense) -> Void = { _ in }
    ) {
        _viewModel = StateObject(wrappedValue: AddExpenseViewModel(group: group))
        self.onClose = onClose
        self.onExpenseCreated = onExpenseCreated
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            AppColors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ExpenseGrabberButton(action: onClose)
                    .padding(.top, AppSpacing.xs)

                content
            }
            .padding(.horizontal, AppSpacing.md)

            if isCurrencySheetPresented {
                currencySheet
            }
        }
        .animation(.easeInOut(duration: 0.22), value: isCurrencySheetPresented)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.step {
        case .amount:
            AddExpenseAmountStepView(
                viewModel: viewModel,
                onCurrencyTap: {
                    isCurrencySheetPresented = true
                }
            )

        case .details:
            AddExpenseDetailsStepView(
                viewModel: viewModel,
                pickerItem: $pickerItem,
                onBack: viewModel.goBack,
                onContinue: {
                    if let expense = viewModel.continueFromDetails() {
                        onExpenseCreated(expense)
                        onClose()
                    }
                }
            )

        case .percentSplit:
            AddExpensePercentStepView(
                viewModel: viewModel,
                onBack: viewModel.goBack,
                onCreate: {
                    if let expense = viewModel.makePercentExpense() {
                        onExpenseCreated(expense)
                        onClose()
                    }
                }
            )

        case .randomSplit:
            AddExpenseRandomStepView(
                viewModel: viewModel,
                onBack: viewModel.goBack,
                onCreate: {
                    if let expense = viewModel.makeRandomExpense() {
                        onExpenseCreated(expense)
                        onClose()
                    }
                }
            )
        }
    }

    private var currencySheet: some View {
        CurrencyPickerSheet(
            currencies: viewModel.currencies,
            selectedCurrency: viewModel.currency,
            onSelect: { currency in
                viewModel.selectCurrency(currency)
                isCurrencySheetPresented = false
            }
        )
        .frame(maxWidth: .infinity)
        .frame(height: AppSizes.bottomSheetHeight)
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: AppRadius.xxl,
                topTrailingRadius: AppRadius.xxl
            )
        )
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .zIndex(10)
    }
}
