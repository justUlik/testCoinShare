//
//  GroupsListView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI

enum GroupsRoute: Hashable {
    case createGroup
    case groupDetails(CSGroup)
}

struct GroupsListView: View {
    @EnvironmentObject private var appState: AppState

    let deps: Dependencies

    @State private var path: [GroupsRoute] = []
    @State private var groups: [CSGroup] = []
    @State private var showProfile = false

    @State private var recentlyDeletedGroup: CSGroup?
    @State private var undoSecondsLeft = 5
    @State private var undoTask: Task<Void, Never>?

    init(deps: Dependencies) {
        self.deps = deps
    }

    private var profileLetter: String {
        appState.profile?.name.first.map { String($0) } ?? "У"
    }

    var body: some View {
        NavigationStack(path: $path) {
            ZStack(alignment: .bottom) {
                AppBackground()

                content

                if recentlyDeletedGroup != nil {
                    UndoDeleteGroupBar(
                        secondsLeft: undoSecondsLeft,
                        onUndo: restoreDeletedGroup
                    )
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.bottom, AppSpacing.xxl)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.2), value: recentlyDeletedGroup)
            .toolbar(.hidden, for: .navigationBar)
            .task {
                await loadGroupsIfNeeded()
            }
            .navigationDestination(for: GroupsRoute.self) { route in
                switch route {
                case .createGroup:
                    CreateGroupView { createdGroup in
                        groups.insert(createdGroup, at: 0)
                        path.removeLast()
                        path.append(.groupDetails(createdGroup))
                    }
                    .environmentObject(appState)

                case .groupDetails(let group):
                    GroupDetailsView(
                        group: group,
                        onGroupDeleted: { deletedGroup in
                            deleteGroup(deletedGroup)
                        }
                    )
                }
            }
            .navigationDestination(isPresented: $showProfile) {
                ProfileView(
                    profile: appState.profile,
                    profileRepo: deps.profileRepo,
                    onUpdate: { profile in
                        appState.profile = profile
                    },
                    onLogout: {
                        appState.profile = nil
                    },
                    onDelete: {
                        appState.profile = nil
                    }
                )
            }
        }
    }

    private var content: some View {
        VStack(spacing: 0) {
            TopPillHeader(
                title: "Мои группы",
                alignment: .leading,
                trailing: {
                    Button {
                        showProfile = true
                    } label: {
                        ProfileBadge(
                            letter: profileLetter,
                            photoData: appState.profile?.photoData
                        )
                    }
                    .buttonStyle(.plain)
                }
            )

            VStack(spacing: AppSpacing.md) {
                ForEach(groups) { group in
                    GroupListCard(group: group) {
                        path.append(.groupDetails(group))
                    }
                }

                ActionCard(
                    title: "Создать группу",
                    systemImage: "plus"
                ) {
                    path.append(.createGroup)
                }

                ActionCard(
                    title: "Присоединиться по коду",
                    systemImage: "number"
                ) {
                }
            }
            .padding(.horizontal, AppSpacing.md)
            .padding(.top, AppSpacing.lg)

            Spacer()
        }
    }

    // MARK: - Load

    private func loadGroupsIfNeeded() async {
        guard groups.isEmpty else { return }

        do {
            groups = try await deps.groupsRepo.fetchGroups()
        } catch {
            groups = []
        }
    }

    // MARK: - Delete / Undo

    private func deleteGroup(_ group: CSGroup) {
        groups.removeAll { $0.id == group.id }
        recentlyDeletedGroup = group
        path = []
        startUndoTimer()
    }

    private func restoreDeletedGroup() {
        guard let group = recentlyDeletedGroup else { return }

        groups.insert(group, at: 0)
        recentlyDeletedGroup = nil
        undoTask?.cancel()
        undoTask = nil
    }

    private func startUndoTimer() {
        undoTask?.cancel()
        undoSecondsLeft = 5

        undoTask = Task {
            while undoSecondsLeft > 0 {
                try? await Task.sleep(for: .seconds(1))

                await MainActor.run {
                    undoSecondsLeft -= 1
                }
            }

            await MainActor.run {
                recentlyDeletedGroup = nil
                undoTask = nil
            }
        }
    }
}
