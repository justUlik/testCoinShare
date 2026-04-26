//
//  GroupSettingsView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import SwiftUI
import PhotosUI

struct GroupSettingsView: View {
    @Environment(\.dismiss) private var dismiss

    @StateObject private var viewModel: GroupSettingsViewModel

    @State private var pickerItem: PhotosPickerItem?
    @State private var memberToDelete: GroupMember?
    @State private var showDeleteGroupAlert = false

    let onUpdate: (CSGroup) -> Void
    let onDelete: () -> Void

    init(
        group: CSGroup,
        onUpdate: @escaping (CSGroup) -> Void,
        onDelete: @escaping () -> Void
    ) {
        _viewModel = StateObject(wrappedValue: GroupSettingsViewModel(group: group))
        self.onUpdate = onUpdate
        self.onDelete = onDelete
    }

    var body: some View {
        ZStack(alignment: .top) {
            AppBackground()

            VStack(spacing: 0) {
                TopPillHeader(
                    title: "Настройки группы",
                    alignment: .centered,
                    leading: {
                        HeaderBackButton {
                            onUpdate(viewModel.currentGroup)
                            dismiss()
                        }
                    }
                )

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        avatarBlock
                            .padding(.top, AppSpacing.huge)

                        changePhotoButton
                            .padding(.top, AppSpacing.lg)

                        nameSection
                            .padding(.top, AppSpacing.huge)

                        membersSection
                            .padding(.top, AppSpacing.xxl)

                        deleteGroupButton
                            .padding(.top, AppSpacing.xxl)
                            .padding(.bottom, AppSpacing.xxxl)
                    }
                    .padding(.horizontal, AppSpacing.xl)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .onChange(of: pickerItem) { _, newValue in
            guard let newValue else { return }

            Task {
                if let data = try? await newValue.loadTransferable(type: Data.self) {
                    await MainActor.run {
                        viewModel.updatePhoto(data)
                        onUpdate(viewModel.currentGroup)
                    }
                }
            }
        }
        .onChange(of: viewModel.groupName) { _, _ in
            onUpdate(viewModel.currentGroup)
        }
        .onChange(of: viewModel.members) { _, _ in
            onUpdate(viewModel.currentGroup)
        }
        .sheet(item: $memberToDelete) { member in
            DeleteMemberSheetView(
                member: member,
                onCancel: {
                    memberToDelete = nil
                },
                onDelete: {
                    viewModel.removeMember(member)
                    onUpdate(viewModel.currentGroup)
                    memberToDelete = nil
                }
            )
            .presentationDetents([.height(430)])
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(AppRadius.xxl)
            .presentationBackground(.clear)
        }
        .alert("Удалить группу?", isPresented: $showDeleteGroupAlert) {
            Button("Отмена", role: .cancel) {
            }

            Button("Удалить", role: .destructive) {
                onDelete()
            }
        } message: {
            Text("Это действие нельзя будет отменить.")
        }
    }

    // MARK: - Avatar

    private var avatarBlock: some View {
        ZStack {
            if let data = viewModel.photoData,
               let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Circle()
                    .fill(AppColors.accentPink)

                Text(viewModel.groupInitial)
                    .font(.system(size: 44, weight: .bold))
                    .foregroundStyle(AppColors.textDark)
            }
        }
        .frame(width: AppSizes.avatarXL, height: AppSizes.avatarXL)
        .clipShape(Circle())
    }

    private var changePhotoButton: some View {
        PhotosPicker(selection: $pickerItem, matching: .images) {
            Text("Изменить фото")
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textPrimary)
        }
    }

    // MARK: - Name

    private var nameSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("Название")
                .font(AppTypography.title)
                .foregroundStyle(AppColors.textPrimary)

            TextField("", text: $viewModel.groupName)
                .font(AppTypography.body)
                .foregroundStyle(AppColors.textPrimary)
                .tint(AppColors.textPrimary)
                .padding(.horizontal, AppSpacing.xl)
                .frame(height: 72)
                .background(AppColors.surface)
                .clipShape(
                    RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                )
        }
    }

    // MARK: - Members

    private var membersSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("Участники")
                .font(AppTypography.title)
                .foregroundStyle(AppColors.textPrimary)

            VStack(spacing: AppSpacing.xl) {
                ForEach(viewModel.members) { member in
                    HStack(spacing: AppSpacing.lg) {
                        GroupMemberAvatarView(
                            title: member.name,
                            hex: member.accentHex
                        )

                        Text(member.name)
                            .font(AppTypography.body)
                            .foregroundStyle(AppColors.textPrimary)

                        Spacer()

                        Button {
                            memberToDelete = member
                        } label: {
                            Image(systemName: "trash.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(AppColors.textPrimary.opacity(0.55))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(AppSpacing.xl)
            .background(AppColors.surface)
            .clipShape(
                RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
            )
        }
    }

    // MARK: - Delete

    private var deleteGroupButton: some View {
        Button {
            showDeleteGroupAlert = true
        } label: {
            Text("Удалить группу")
                .font(AppTypography.body)
                .foregroundStyle(AppColors.negative)
                .frame(maxWidth: .infinity)
                .frame(height: AppSizes.primaryButtonHeight)
        }
        .buttonStyle(.plain)
    }
}