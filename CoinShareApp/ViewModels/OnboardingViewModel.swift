//
//  OnboardingViewModel.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import Foundation
import Combine

@MainActor
final class OnboardingViewModel: ObservableObject {
    @Published var name: String = ""
    @Published var photoData: Data?

    private let profileRepo: ProfileRepositoryProtocol

    init(profileRepo: ProfileRepositoryProtocol) {
        self.profileRepo = profileRepo
    }

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canContinue: Bool {
        !trimmedName.isEmpty
    }

    var avatarLetter: String? {
        trimmedName.first.map { String($0).uppercased() }
    }

    func setPhoto(_ data: Data) {
        photoData = data
    }

    func saveProfile() async -> UserProfile? {
        guard canContinue else { return nil }

        do {
            var profile = try await profileRepo.saveName(trimmedName)

            if let photoData {
                profile = try await profileRepo.savePhotoData(photoData)
            }

            return profile
        } catch {
            return nil
        }
    }
}
