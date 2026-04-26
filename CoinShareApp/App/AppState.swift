//
//  AppState.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import Foundation
import Combine

@MainActor
final class AppState: ObservableObject {
    @Published var profile: UserProfile?

    var hasName: Bool {
        guard let name = profile?.name else {
            return false
        }

        return !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
