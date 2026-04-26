//
//  GroupsRepository.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import Foundation

protocol GroupsRepositoryProtocol {
    func fetchGroups() async throws -> [CSGroup]

    func createGroup(
        name: String,
        members: [GroupMember]
    ) async throws -> CSGroup

    func updateGroup(_ group: CSGroup) async throws -> CSGroup

    func deleteGroup(id: UUID) async throws

    func joinByCode(_ code: String) async throws -> CSGroup
}

@MainActor
final class GroupsRepository: GroupsRepositoryProtocol {
    private var groupsStorage: [CSGroup] = []
    private var expensesStorage: [UUID: [Expense]] = [:]

    init() {
        seed()
    }

    func fetchGroups() async throws -> [CSGroup] {
        groupsStorage
    }

    func createGroup(
        name: String,
        members: [GroupMember]
    ) async throws -> CSGroup {
        let code = InviteLinkBuilder.makeCode()
        let link = InviteLinkBuilder.makeLink(code: code)

        let group = CSGroup(
            name: name,
            inviteCode: code,
            inviteLink: link,
            members: members
        )

        groupsStorage.insert(group, at: 0)
        expensesStorage[group.id] = []

        return group
    }

    func updateGroup(_ group: CSGroup) async throws -> CSGroup {
        if let index = groupsStorage.firstIndex(where: { $0.id == group.id }) {
            groupsStorage[index] = group
        }

        return group
    }

    func deleteGroup(id: UUID) async throws {
        groupsStorage.removeAll { $0.id == id }
        expensesStorage[id] = nil
    }

    func joinByCode(_ code: String) async throws -> CSGroup {
        if let group = groupsStorage.first(where: { $0.inviteCode == code }) {
            return group
        }

        throw GroupsRepositoryError.groupNotFound
    }

    func expenses(for groupID: UUID) async throws -> [Expense] {
        expensesStorage[groupID] ?? []
    }

    func addExpense(
        _ expense: Expense,
        to groupID: UUID
    ) async throws {
        var existing = expensesStorage[groupID] ?? []
        existing.insert(expense, at: 0)
        expensesStorage[groupID] = existing
    }

    private func seed() {
        let ulyana = GroupMember(
            name: "Ульяна",
            accentHex: "#98E05A"
        )

        let masha = GroupMember(
            name: "Маша",
            accentHex: "#F33D7A"
        )

        let group = CSGroup(
            name: "Стамбул",
            inviteCode: "AB12CD",
            inviteLink: "coinshare://AB12CD",
            members: [
                ulyana,
                masha
            ]
        )

        groupsStorage = [group]

        expensesStorage[group.id] = [
            Expense(
                title: "Кофе",
                amount: 7200,
                currency: "RUB",
                paidBy: ulyana.id,
                splitMethod: .equal,
                participants: [
                    ExpenseParticipant(memberID: ulyana.id, share: 3600),
                    ExpenseParticipant(memberID: masha.id, share: 3600)
                ],
                category: .coffee
            )
        ]
    }
}

enum GroupsRepositoryError: Error {
    case groupNotFound
}
