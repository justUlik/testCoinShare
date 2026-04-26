//
//  CreateGroupViewModel.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import Foundation
import Combine

@MainActor
final class CreateGroupViewModel: ObservableObject {
    @Published var groupName: String = ""

    var trimmedGroupName: String {
        groupName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canContinue: Bool {
        !trimmedGroupName.isEmpty
    }

    func createGroup(
        currentUserName: String?,
        photoData: Data? = nil
    ) -> CSGroup {
        let normalizedName = makeDisplayName(from: trimmedGroupName)
        let code = InviteLinkBuilder.makeCode()
        let link = InviteLinkBuilder.makeLink(code: code)

        let palette = [
            "#98E05A",
            "#F33D7A",
            "#F7DC13",
            "#71D6D8"
        ]

        var members: [GroupMember] = []

        if let currentUserName,
           !currentUserName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            members.append(
                GroupMember(
                    name: currentUserName,
                    accentHex: palette[0]
                )
            )
        }

        members.append(contentsOf: [
            GroupMember(name: "Глаша", accentHex: palette[1]),
            GroupMember(name: "Маша", accentHex: palette[2]),
            GroupMember(name: "Даша", accentHex: palette[3])
        ])

        return CSGroup(
            name: normalizedName,
            inviteCode: code,
            inviteLink: link,
            members: members,
            photoData: photoData
        )
    }

    private func makeDisplayName(from value: String) -> String {
        guard !value.isEmpty else { return value }

        let parts = value.split(separator: " ", omittingEmptySubsequences: false)
        guard let first = parts.first else { return value }

        let firstWord = first.prefix(1).uppercased() + first.dropFirst().lowercased()
        let tail = parts.dropFirst().joined(separator: " ")

        return tail.isEmpty ? firstWord : firstWord + " " + tail
    }
}
