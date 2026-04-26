//
//  Dependencies.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import Foundation

struct Dependencies {
    let profileRepo: ProfileRepositoryProtocol
    let groupsRepo: GroupsRepositoryProtocol

    static func makeMock() -> Dependencies {
        Dependencies(
            profileRepo: MockProfileRepository(),
            groupsRepo: GroupsRepository()
        )
    }
}
