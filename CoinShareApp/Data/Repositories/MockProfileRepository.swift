//
//  MockProfileRepository.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import Foundation

final class MockProfileRepository: ProfileRepositoryProtocol {
    private var profile: UserProfile?

    func loadProfile() async throws -> UserProfile? {
        profile
    }

    func saveName(_ name: String) async throws -> UserProfile {
        let profile = UserProfile(
            id: UUID().uuidString,
            name: name,
            photoData: nil
        )

        self.profile = profile
        return profile
    }

    func savePhotoData(_ data: Data) async throws -> UserProfile {
        let profile = UserProfile(
            id: self.profile?.id ?? UUID().uuidString,
            name: self.profile?.name ?? "",
            photoData: data
        )

        self.profile = profile
        return profile
    }

    func reset() async {
        profile = nil
    }
}
