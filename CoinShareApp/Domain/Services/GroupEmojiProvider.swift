//
//  GroupEmojiProvider.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import Foundation

enum GroupEmojiProvider {
    private static let emojis = [
        "🌴", "✈️", "🏖️", "🍕", "🎉", "🏔️", "🚗", "🧳",
        "🍹", "☀️", "🎈", "💸", "🪩", "🏡", "🎯", "🌊"
    ]

    static func random() -> String {
        emojis.randomElement() ?? "🎉"
    }
}
