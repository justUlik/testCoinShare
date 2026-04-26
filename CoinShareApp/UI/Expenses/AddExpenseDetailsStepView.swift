//
//  AddExpenseDetailsStepView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI
import PhotosUI

struct AddExpenseDetailsStepView: View {
    @ObservedObject var viewModel: AddExpenseViewModel

    @Binding var pickerItem: PhotosPickerItem?

    let onBack: () -> Void
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                    ExpenseBackButton(action: onBack)

                    participantsBlock

                    splitOptionsBlock

                    additionalFieldsBlock

                    addPhotoBlock
                }
                .padding(.top, AppSpacing.md)
                .padding(.horizontal, AppSpacing.sm)
                .padding(.bottom, 100)
            }

            ExpensePrimaryButton(
                title: "Продолжить",
                action: onContinue
            )
            .padding(.horizontal, AppSpacing.sm)
            .padding(.bottom, AppSpacing.xxl)
        }
    }

    // MARK: - Participants

    private var participantsBlock: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Участники")
                .font(AppTypography.title)
                .foregroundStyle(AppColors.textPrimary)

            ExpenseMemberRowView(
                members: viewModel.members,
                mode: .participants,
                isSelected: { member in
                    viewModel.isParticipantSelected(member)
                },
                onTap: { member in
                    viewModel.toggleParticipant(member)
                }
            )
        }
    }

    // MARK: - Split

    private var splitOptionsBlock: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Поделить")
                .font(AppTypography.title)
                .foregroundStyle(AppColors.textPrimary)

            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                ForEach(AddExpenseViewModel.SplitOption.allCases, id: \.self) { option in
                    Button {
                        viewModel.selectSplitOption(option)
                    } label: {
                        HStack(spacing: AppSpacing.sm) {
                            Circle()
                                .fill(
                                    viewModel.selectedSplitOption == option
                                    ? AppColors.accentGreen
                                    : AppColors.white.opacity(0.16)
                                )
                                .frame(width: AppSpacing.lg, height: AppSpacing.lg)

                            Text(option.title)
                                .font(AppTypography.body)
                                .foregroundStyle(AppColors.textPrimary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Additional

    private var additionalFieldsBlock: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("Дополнительно")
                .font(AppTypography.title)
                .foregroundStyle(AppColors.textPrimary)

            TextField(
                "",
                text: $viewModel.title,
                prompt: Text("Название траты")
                    .foregroundStyle(AppColors.textPlaceholder)
            )
            .expenseTextFieldStyle()

            TextField(
                "",
                text: $viewModel.note,
                prompt: Text("Заметки")
                    .foregroundStyle(AppColors.textPlaceholder)
            )
            .expenseTextFieldStyle()
        }
    }

    // MARK: - Photo

    private var addPhotoBlock: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            PhotosPicker(selection: $pickerItem, matching: .images) {
                HStack {
                    Text("Добавить фото")
                        .font(AppTypography.body)

                    Spacer()

                    Image(systemName: "paperclip")
                        .font(.system(size: 28, weight: .semibold))
                }
                .foregroundStyle(AppColors.textPrimary)
                .frame(height: 56)
            }
            .onChange(of: pickerItem) { _, newValue in
                Task {
                    guard let newValue else { return }

                    if let data = try? await newValue.loadTransferable(type: Data.self) {
                        viewModel.addPhoto(data)
                    }
                }
            }

            if !viewModel.photoItems.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppSpacing.xs) {
                        ForEach(Array(viewModel.photoItems.enumerated()), id: \.offset) { _, data in
                            if let image = UIImage(data: data) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: AppSizes.primaryButtonHeight, height: AppSizes.primaryButtonHeight)
                                    .clipShape(
                                        RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                                    )
                            }
                        }
                    }
                }
            }
        }
    }
}
