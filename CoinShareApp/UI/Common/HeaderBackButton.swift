//
//  HeaderBackButton.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import SwiftUI

struct HeaderBackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.left")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(AppColors.textDark)
                .frame(width: 32, height: 32)
        }
        .buttonStyle(.plain)
    }
}