//
//  OnboardingView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import SwiftUI
import PhotosUI

struct OnboardingView: View {
    @StateObject private var viewModel: OnboardingViewModel
    @State private var pickerItem: PhotosPickerItem?

    let onFinished: (UserProfile) -> Void

    init(
        profileRepo: ProfileRepositoryProtocol,
        onFinished: @escaping (UserProfile) -> Void
    ) {
        _viewModel = StateObject(
            wrappedValue: OnboardingViewModel(profileRepo: profileRepo)
        )
        self.onFinished = onFinished
    }

    var body: some View {
        ZStack {
            AppBackground()

            VStack(spacing: 0) {
                TopPillHeader(
                    title: "CoinShare",
                    alignment: .centered
                )

                Spacer()

                VStack(spacing: AppSpacing.lg) {
                    avatar

                    addPhotoButton

                    nameField
                        .padding(.top, AppSpacing.xxxl)
                }

                Spacer()

                PrimaryCapsuleButton(
                    title: "Стартуем",
                    isEnabled: viewModel.canContinue
                ) {
                    Task {
                        if let profile = await viewModel.saveProfile() {
                            onFinished(profile)
                        }
                    }
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.bottom, AppSpacing.xl)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .onChange(of: pickerItem) { _, newValue in
            guard let newValue else { return }

            Task {
                if let data = try? await newValue.loadTransferable(type: Data.self) {
                    viewModel.setPhoto(data)
                }
            }
        }
    }

    @ViewBuilder
    private var avatar: some View {
        if let data = viewModel.photoData,
           let image = Image(data: data) {
            image
                .resizable()
                .scaledToFill()
                .frame(width: AppSizes.avatarXL, height: AppSizes.avatarXL)
                .clipShape(Circle())
        } else {
            ZStack {
                Circle()
                    .fill(AppColors.accentPink)

                if let letter = viewModel.avatarLetter {
                    Text(letter)
                        .font(.system(size: 44, weight: .bold))
                        .foregroundStyle(AppColors.textDark)
                } else {
                    Image(systemName: "person.fill")
                        .font(.system(size: 42, weight: .semibold))
                        .foregroundStyle(AppColors.textDark)
                }
            }
            .frame(width: AppSizes.avatarXL, height: AppSizes.avatarXL)
        }
    }

    private var addPhotoButton: some View {
        PhotosPicker(selection: $pickerItem, matching: .images) {
            Text("Добавить фото")
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textPrimary)
        }
    }

    private var nameField: some View {
        TextField(
            "",
            text: $viewModel.name,
            prompt: Text("Твое имя")
                .foregroundStyle(AppColors.textPlaceholder)
        )
        .font(.system(size: 44, weight: .bold))
        .foregroundStyle(AppColors.textPrimary)
        .multilineTextAlignment(.center)
        .autocorrectionDisabled()
        .textInputAutocapitalization(.words)
        .padding(.horizontal, AppSpacing.xl)
    }
}
