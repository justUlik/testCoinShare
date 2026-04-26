//
//  UserProfile.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import Foundation

struct UserProfile: Identifiable, Equatable, Codable {
    let id: String
    var name: String
    var photoData: Data?
}
