//
//  GroupsListViewModel.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import Foundation
import Combine

@MainActor
final class GroupsListViewModel: ObservableObject {
    @Published private(set) var groups: [CSGroup] = []
    @Published var recentlyDeletedGroup: CSGroup?
    @Published var undoSecondsLeft: Int = 5

    private let groupsRepository: GroupsRepositoryProtocol
    private var undoTask: Task<Void, Never>?

    init(groupsRepository: GroupsRepositoryProtocol) {
        self.groupsRepository = groupsRepository
    }

    func loadGroups() async {
        do {
            groups = try await groupsRepository.fetchGroups()
        } catch {
            groups = []
        }
    }

    func addGroup(_ group: CSGroup) {
        groups.insert(group, at: 0)
    }

    func deleteGroup(_ group: CSGroup) {
        groups.removeAll { $0.id == group.id }
        recentlyDeletedGroup = group
        startUndoTimer()
    }

    func restoreDeletedGroup() {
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
