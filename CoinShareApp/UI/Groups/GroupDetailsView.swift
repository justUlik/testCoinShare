//
//  GroupDetailsView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import SwiftUI

struct GroupDetailsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: GroupDetailsViewModel

    @State private var showAddExpense = false
    @State private var showInviteSheet = false
    @State private var selectedExpense: Expense?

    let onGroupDeleted: (CSGroup) -> Void

    init(
        group: CSGroup,
        onGroupDeleted: @escaping (CSGroup) -> Void = { _ in }
    ) {
        _viewModel = StateObject(wrappedValue: GroupDetailsViewModel(group: group))
        self.onGroupDeleted = onGroupDeleted
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottomTrailing) {
                AppBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        groupHeader(safeTop: geo.safeAreaInsets.top)
                            .padding(.bottom, AppSpacing.lg)

                        VStack(spacing: AppSpacing.lg) {
                            GroupAmountCardView(
                                common: viewModel.commonAmounts,
                                personal: viewModel.personalAmounts
                            )

                            GroupTabSwitcherView(
                                selectedTab: viewModel.selectedTab,
                                onSelect: viewModel.selectTab
                            )

                            tabContent
                        }
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.bottom, 140)
                    }
                }
                .ignoresSafeArea(edges: .top)

                AddExpenseFloatingButton {
                    showAddExpense = true
                }
                .padding(.trailing, AppSpacing.md)
                .padding(.bottom, AppSpacing.xs)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(isPresented: $showAddExpense) {
            AddExpenseOverlayView(
                group: viewModel.group,
                onClose: {
                    showAddExpense = false
                },
                onExpenseCreated: { expense in
                    viewModel.addExpense(expense)
                    showAddExpense = false
                }
            )
            .background(BackgroundClearView())
        }
        .sheet(isPresented: $showInviteSheet) {
            InviteSheetView(
                inviteLink: viewModel.group.inviteLink,
                inviteCode: viewModel.group.inviteCode
            )
            .presentationDetents([.height(400)])
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(AppRadius.xxl)
            .presentationBackground(.clear)
        }
        .fullScreenCover(item: $selectedExpense) { expense in
            ExpenseDetailsOverlayView(
                expense: expense,
                group: viewModel.group,
                onClose: {
                    selectedExpense = nil
                }
            )
            .background(BackgroundClearView())
        }
    }

    // MARK: - Header

    private func groupHeader(safeTop: CGFloat) -> some View {
        VStack(spacing: 0) {
            headerTopRow
                .padding(.horizontal, AppSpacing.xl)
                .padding(.top, safeTop + AppSpacing.lg)

            VStack(spacing: AppSpacing.sm) {
                Text(viewModel.group.name)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(AppColors.textDark)
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text(viewModel.membersCountText)
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.textDark.opacity(0.85))

                membersRow
                    .padding(.top, AppSpacing.lg)
            }
            .padding(.horizontal, AppSpacing.xl)
            .padding(.top, AppSpacing.huge + AppSpacing.xxs)
            .padding(.bottom, AppSpacing.xxl)
        }
        .frame(maxWidth: .infinity)
        .background(AppColors.white)
        .clipShape(
            RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous)
        )
    }

    private var headerTopRow: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))

                    Text("Группы")
                        .font(.system(size: 16, weight: .medium))
                }
                .foregroundStyle(AppColors.textDark)
            }
            .buttonStyle(.plain)

            Spacer()

            NavigationLink {
                GroupSettingsView(
                    group: viewModel.group,
                    onUpdate: { updatedGroup in
                        viewModel.updateGroup(updatedGroup)
                    },
                    onDelete: {
                        onGroupDeleted(viewModel.group)
                    }
                )
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(AppColors.textDark)
            }
            .buttonStyle(.plain)
        }
    }

    private var membersRow: some View {
        HStack(spacing: AppSpacing.xs) {
            ForEach(viewModel.group.members) { member in
                GroupMemberAvatarView(
                    title: member.name,
                    hex: member.accentHex
                )
            }

            GroupAddMemberAvatarView {
                showInviteSheet = true
            }
        }
    }

    // MARK: - Tab Content

    @ViewBuilder
    private var tabContent: some View {
        switch viewModel.selectedTab {
        case .history:
            VStack(spacing: AppSpacing.lg) {
                ForEach(viewModel.historySections) { section in
                    HistorySectionCardView(
                        section: section,
                        onTap: { item in
                            selectedExpense = viewModel.expense(for: item)
                        }
                    )
                }
            }

        case .statistics:
            VStack(spacing: AppSpacing.lg) {
                StatisticsCard(title: "Балансы") {
                    VStack(spacing: AppSpacing.lg) {
                        ForEach(viewModel.balances) { row in
                            BalanceRowView(row: row)
                        }
                    }
                }

                StatisticsCard(title: "Рейтинг транжирства") {
                    VStack(spacing: AppSpacing.lg) {
                        ForEach(viewModel.spenderRows) { row in
                            SpenderRowView(row: row)
                        }
                    }
                }

                StatisticsCard(title: "Как рассчитаться") {
                    VStack(spacing: AppSpacing.lg) {
                        ForEach(viewModel.settlementSteps) { step in
                            SettlementRowView(step: step) {
                                viewModel.toggleSettlementStep(id: step.id)
                            }
                        }
                    }
                }
            }
        }
    }
}