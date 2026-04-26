//
//  GroupSettingsViewModel.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import Foundation
import Combine

@MainActor
final class GroupSettingsViewModel: ObservableObject {
    @Published var groupName: String
    @Published var members: [GroupMember]
    @Published var photoData: Data?

    private let originalGroup: CSGroup

    init(group: CSGroup) {
        self.originalGroup = group
        self.groupName = group.name
        self.members = group.members
        self.photoData = group.photoData
    }

    var groupInitial: String {
        groupName.first.map { String($0).uppercased() } ?? "У"
    }

    var currentGroup: CSGroup {
        var group = originalGroup
        group.name = normalizedGroupName
        group.members = members
        group.photoData = photoData
        return group
    }

    private var normalizedGroupName: String {
        groupName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func updatePhoto(_ data: Data) {
        photoData = data
    }

    func removeMember(_ member: GroupMember) {
        members.removeAll { $0.id == member.id }
    }
}
