//
//  InviteLinkBuilder.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import Foundation

enum InviteLinkBuilder {
    static func makeCode(length: Int = 6) -> String {
        let symbols = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        return String((0..<length).map { _ in symbols.randomElement()! })
    }

    static func makeLink(code: String) -> String {
        "coinshare://join/\(code)"
    }
}
