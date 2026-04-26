//
//  ProfileRepository.swift
//  CoinShare
//
//  Created by Ulyana Eskova on 01.02.2026.
//

import Foundation

protocol ProfileRepositoryProtocol {
    func loadProfile() async throws -> UserProfile?
    func saveName(_ name: String) async throws -> UserProfile
    func savePhotoData(_ data: Data) async throws -> UserProfile
    func reset() async
}
