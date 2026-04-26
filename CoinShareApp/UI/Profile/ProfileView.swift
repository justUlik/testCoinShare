//
//  ProfileView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import SwiftUI
import PhotosUI

struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var photoData: Data?
    @State private var pickerItem: PhotosPickerItem?

    let profileRepo: ProfileRepositoryProtocol
    let onUpdate: (UserProfile) -> Void
    let onLogout: () -> Void
    let onDelete: () -> Void

    init(
        profile: UserProfile?,
        profileRepo: ProfileRepositoryProtocol,
        onUpdate: @escaping (UserProfile) -> Void,
        onLogout: @escaping () -> Void,
        onDelete: @escaping () -> Void
    ) {
        self.profileRepo = profileRepo
        self.onUpdate = onUpdate
        self.onLogout = onLogout
        self.onDelete = onDelete

        _name = State(initialValue: profile?.name ?? "")
        _photoData = State(initialValue: profile?.photoData)
    }

    var body: some View {
        ZStack {
            AppBackground()

            VStack(spacing: 0) {
                TopPillHeader(
                    title: "Профиль",
                    alignment: .centered,
                    leading: {
                        HeaderBackButton {
                            dismiss()
                        }
                    }
                )

                Spacer()
                    .frame(height: AppSpacing.huge)

                avatar

                changePhotoButton
                    .padding(.top, AppSpacing.lg)

                nameField
                    .padding(.top, AppSpacing.xxxl)

                Spacer()

                PrimaryCapsuleButton(
                    title: "Выход",
                    isEnabled: true
                ) {
                    onLogout()
                    dismiss()
                }
                .padding(.horizontal, AppSpacing.xl)

                Button {
                    onDelete()
                    dismiss()
                } label: {
                    Text("Удалить аккаунт")
                        .font(AppTypography.body)
                        .foregroundStyle(AppColors.accentPink)
                        .frame(height: AppSizes.primaryButtonHeight)
                }
                .buttonStyle(.plain)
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

                    do {
                        let updatedProfile = try await profileRepo.savePhotoData(data)
                        onUpdate(updatedProfile)
                    } catch {
                    }
                }
            }
        }
        .onChange(of: name) { _, newValue in
            Task {
                let trimmedName = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmedName.isEmpty else { return }

                do {
                    let updatedProfile = try await profileRepo.saveName(trimmedName)

                    if let photoData {
                        let profileWithPhoto = try await profileRepo.savePhotoData(photoData)
                        onUpdate(profileWithPhoto)
                    } else {
                        onUpdate(updatedProfile)
                    }
                } catch {
                }
            }
        }
    }

    @ViewBuilder
    private var avatar: some View {
        if let photoData,
           let image = Image(data: photoData) {
            image
                .resizable()
                .scaledToFill()
                .frame(width: AppSizes.avatarXL, height: AppSizes.avatarXL)
                .clipShape(Circle())
        } else {
            ZStack {
                Circle()
                    .fill(AppColors.accentPink)

                Text(initial)
                    .font(.system(size: 44, weight: .bold))
                    .foregroundStyle(AppColors.textDark)
            }
            .frame(width: AppSizes.avatarXL, height: AppSizes.avatarXL)
        }
    }

    private var changePhotoButton: some View {
        PhotosPicker(selection: $pickerItem, matching: .images) {
            Text("Изменить фото")
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textPrimary)
        }
    }

    private var nameField: some View {
        TextField(
            "",
            text: $name,
            prompt: Text("Твое имя")
                .foregroundStyle(AppColors.textPlaceholder)
        )
        .font(.system(size: 62, weight: .bold))
        .foregroundStyle(AppColors.textPrimary)
        .multilineTextAlignment(.center)
        .autocorrectionDisabled()
        .textInputAutocapitalization(.words)
        .padding(.horizontal, AppSpacing.xl)
    }

    private var initial: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
            .first
            .map { String($0).uppercased() } ?? "У"
    }
}
