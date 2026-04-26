//
//  AppColors.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI

enum AppColors {
    static let background = Color(red: 10 / 255, green: 9 / 255, blue: 3 / 255)
    static let surface = Color(red: 22 / 255, green: 22 / 255, blue: 24 / 255)
    static let surfaceSecondary = Color(hex: "#1B1B1B")

    static let white = Color.white
    static let black = Color.black

    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.72)
    static let textTertiary = Color.white.opacity(0.42)
    static let textPlaceholder = Color(hex: "#A9A9A9")

    static let textDark = Color.black

    static let accentPink = Color(hex: "#F33D7A")
    static let accentGreen = Color(hex: "#98E05A")
    static let accentYellow = Color(hex: "#F7DC13")
    static let accentCyan = Color(hex: "#71D6D8")

    static let positive = accentGreen
    static let negative = Color(hex: "#FF5C5C")

    static let divider = Color.white.opacity(0.08)
    static let overlay = Color.black.opacity(0.55)
}
