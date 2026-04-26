//
//  CSGroup.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import Foundation

struct CSGroup: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var inviteCode: String
    var inviteLink: String
    var members: [GroupMember]
    var photoData: Data?

    init(
        id: UUID = UUID(),
        name: String,
        inviteCode: String,
        inviteLink: String,
        members: [GroupMember] = [],
        photoData: Data? = nil
    ) {
        self.id = id
        self.name = name
        self.inviteCode = inviteCode
        self.inviteLink = inviteLink
        self.members = members
        self.photoData = photoData
    }
}
