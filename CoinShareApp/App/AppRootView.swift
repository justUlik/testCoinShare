//
//  AppRootView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI

struct AppRootView: View {
    @StateObject private var appState = AppState()
    @State private var showsSplash = true
    @State private var isInitialized = false

    private let deps = Dependencies.makeMock()

    var body: some View {
        Group {
            if showsSplash {
                SplashView()
            } else {
                AppRouterView(deps: deps)
                    .environmentObject(appState)
            }
        }
        .task {
            await initializeIfNeeded()
        }
    }

    // MARK: - Initialization

    @MainActor
    private func initializeIfNeeded() async {
        guard !isInitialized else { return }
        isInitialized = true

        appState.profile = try? await deps.profileRepo.loadProfile()

        try? await Task.sleep(for: .milliseconds(1400))
        showsSplash = false
    }
}
