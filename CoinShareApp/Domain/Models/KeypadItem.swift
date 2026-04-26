//
//  KeypadItem.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import Foundation

enum KeypadItem: Hashable {
    case number(String)
    case dot
    case submit

    var title: String? {
        switch self {
        case .number(let v): return v
        case .dot: return "."
        case .submit: return nil
        }
    }

    var icon: String? {
        switch self {
        case .submit: return "arrow.right"
        default: return nil
        }
    }

    var isPrimary: Bool {
        if case .submit = self { return true }
        return false
    }
}
