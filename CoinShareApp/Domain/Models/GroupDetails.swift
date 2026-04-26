//
//  GroupDetails.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import Foundation

enum ExpenseCategory: String, Codable, Hashable {
    case food
    case transport
    case coffee
    case housing
    case other
}

struct GroupAmountBlock: Hashable {
    var title: String
    var rows: [String]
}

struct ExpenseHistorySection: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var items: [ExpenseHistoryItem]
}

struct ExpenseHistoryItem: Identifiable, Hashable {
    let id = UUID()
    var expenseID: UUID?
    var icon: String
    var title: String
    var subtitle: String
    var amount: String
    var category: ExpenseCategory
}

struct GroupBalanceRow: Identifiable, Hashable {
    let id = UUID()
    var memberName: String
    var amount: String
    var isPositive: Bool
}

struct GroupSpenderRow: Identifiable, Hashable {
    let id = UUID()
    var memberName: String
    var amount: String
}

struct SettlementStep: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var subtitle: String
    var amount: String
    var isCompleted: Bool
}
