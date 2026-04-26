//
//  CreateGroupView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import SwiftUI
import PhotosUI

struct CreateGroupView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var appState: AppState

    @StateObject private var viewModel = CreateGroupViewModel()

    @State private var pickerItem: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var randomEmoji = GroupEmojiProvider.random()

    let onGroupCreated: (CSGroup) -> Void

    init(onGroupCreated: @escaping (CSGroup) -> Void) {
        self.onGroupCreated = onGroupCreated
    }

    var body: some View {
        ZStack(alignment: .top) {
            AppBackground()

            VStack(spacing: 0) {
                TopPillHeader(
                    title: "Новая группа",
                    alignment: .centered,
                    leading: {
                        HeaderBackButton {
                            dismiss()
                        }
                    }
                )

                Spacer()
                    .frame(height: AppSpacing.massive + AppSpacing.md)

                VStack(spacing: 0) {
                    avatarBlock

                    Spacer()
                        .frame(height: AppSpacing.xl)

                    addPhotoButton

                    Spacer()
                        .frame(height: AppSpacing.xxxl + AppSpacing.xxs)

                    nameField
                }

                Spacer()
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryCapsuleButton(
                    title: "Пригласить людей",
                    isEnabled: viewModel.canContinue
                ) {
                    let group = viewModel.createGroup(
                        currentUserName: appState.profile?.name
                    )

                    onGroupCreated(group)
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
                    photoData = data
                }
            }
        }
    }

    // MARK: - Avatar

    @ViewBuilder
    private var avatarBlock: some View {
        if let photoData,
           let image = UIImage(data: photoData) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: AppSizes.avatarXL, height: AppSizes.avatarXL)
                .clipShape(Circle())
        } else {
            ZStack {
                Circle()
                    .fill(AppColors.accentPink)

                Text(randomEmoji)
                    .font(.system(size: 44))
            }
            .frame(width: AppSizes.avatarXL, height: AppSizes.avatarXL)
        }
    }

    // MARK: - Add Photo

    private var addPhotoButton: some View {
        PhotosPicker(selection: $pickerItem, matching: .images) {
            Text("Добавить фото")
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textPrimary)
        }
    }

    // MARK: - Name Field

    private var nameField: some View {
        TextField(
            "",
            text: $viewModel.groupName,
            prompt: Text("Название")
                .foregroundStyle(AppColors.textPlaceholder)
        )
        .font(.system(size: 62, weight: .bold))
        .foregroundStyle(AppColors.textPrimary)
        .multilineTextAlignment(.center)
        .autocorrectionDisabled()
        .textInputAutocapitalization(.sentences)
        .minimumScaleFactor(0.45)
        .lineLimit(1)
        .padding(.horizontal, AppSpacing.xl)
    }
}