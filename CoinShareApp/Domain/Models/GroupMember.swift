//
//  GroupMember.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import Foundation

struct GroupMember: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var accentHex: String

    init(
        id: UUID = UUID(),
        name: String,
        accentHex: String = "#98E05A"
    ) {
        self.id = id
        self.name = name
        self.accentHex = accentHex
    }
}


extension GroupMember {
    var initial: String {
        name.first.map { String($0).uppercased() } ?? ""
    }

    var nameInstrumental: String {
        switch name.lowercased() {
        case "ульяна":
            return "Ульяной"
        case "глаша":
            return "Глашей"
        case "маша":
            return "Машей"
        case "даша":
            return "Дашей"
        case "жора":
            return "Жорой"
        case "дима":
            return "Димой"
        default:
            return name
        }
    }

    var nameInAccusative: String {
        switch name.lowercased() {
        case "ульяна":
            return "Ульяну"
        case "глаша":
            return "Глашу"
        case "маша":
            return "Машу"
        case "даша":
            return "Дашу"
        case "жора":
            return "Жору"
        case "дима":
            return "Диму"
        default:
            return name
        }
    }
}
