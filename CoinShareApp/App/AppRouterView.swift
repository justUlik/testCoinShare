//
//  AppRouterView.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI

struct AppRouterView: View {
    @EnvironmentObject private var appState: AppState

    let deps: Dependencies

    var body: some View {
        Group {
            if appState.hasName {
                GroupsListView(
                    deps: deps
                )
                .environmentObject(appState)

            } else {
                OnboardingView(
                    profileRepo: deps.profileRepo,
                    onFinished: { profile in
                        appState.profile = profile
                    }
                )
            }
        }
    }
}
