//
//  AddExpenseViewModel.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import Foundation
import Combine
import UIKit

@MainActor
final class AddExpenseViewModel: ObservableObject {
    enum Step {
        case amount
        case details
        case percentSplit
        case randomSplit
    }

    enum SplitOption: String, CaseIterable {
        case equal
        case percent
        case random

        var title: String {
            switch self {
            case .equal:
                return "Поровну"
            case .percent:
                return "Долями"
            case .random:
                return "Случайно"
            }
        }
    }

    struct CurrencyItem: Identifiable, Hashable {
        let id: String
        let title: String
        let subtitle: String
    }

    @Published var step: Step = .amount
    @Published var amount: String = "0"
    @Published var currency: String = "RUB"
    @Published var selectedMemberID: UUID?
    @Published var selectedParticipants: Set<UUID> = []
    @Published var selectedSplitOption: SplitOption = .equal
    @Published var title: String = ""
    @Published var note: String = ""
    @Published var photoItems: [Data] = []
    @Published var percentValues: [UUID: String] = [:]
    @Published var rouletteAngle: Double = 0
    @Published var randomFocusedMemberID: UUID?

    let group: CSGroup
    let modeTitle = "Оплачено"

    var members: [GroupMember] {
        group.members
    }

    var amountText: String {
        amount
    }

    var currencies: [CurrencyItem] {
        [
            .init(id: "RUB", title: "RUB", subtitle: "Российские рубли"),
            .init(id: "USD", title: "USD", subtitle: "Американские доллары"),
            .init(id: "EUR", title: "EUR", subtitle: "Евро"),
            .init(id: "JPY", title: "JPY", subtitle: "Японские иены"),
            .init(id: "GBP", title: "GBP", subtitle: "Британские фунты стерлингов"),
            .init(id: "CNY", title: "CNY", subtitle: "Китайские юани"),
            .init(id: "CHF", title: "CHF", subtitle: "Швейцарские франки"),
            .init(id: "CAD", title: "CAD", subtitle: "Канадские доллары"),
            .init(id: "HKD", title: "HKD", subtitle: "Гонконгские доллары")
        ]
    }

    var rows: [[KeypadItem]] {
        [
            [.number("7"), .number("8"), .number("9")],
            [.number("4"), .number("5"), .number("6")],
            [.number("1"), .number("2"), .number("3")],
            [.dot, .number("0"), .submit]
        ]
    }

    var percentTotal: Decimal {
        percentValues.values.reduce(Decimal(0)) { result, raw in
            let clean = raw
                .replacingOccurrences(of: "%", with: "")
                .replacingOccurrences(of: ",", with: ".")

            return result + (Decimal(string: clean) ?? 0)
        }
    }

    var isPercentSplitValid: Bool {
        percentTotal == 100
    }

    init(group: CSGroup) {
        self.group = group
        self.selectedMemberID = group.members.first?.id

        if let first = group.members.first?.id {
            self.selectedParticipants = [first]
            self.randomFocusedMemberID = first
        }

        for member in group.members {
            percentValues[member.id] = ""
        }
    }

    func selectCurrency(_ value: String) {
        currency = value
        haptic(.light)
    }

    func selectPayer(_ member: GroupMember) {
        selectedMemberID = member.id
        selectedParticipants = [member.id]
        haptic(.light)
    }

    func isPayerSelected(_ member: GroupMember) -> Bool {
        selectedMemberID == member.id
    }

    func toggleParticipant(_ member: GroupMember) {
        if selectedParticipants.contains(member.id) {
            selectedParticipants.remove(member.id)
        } else {
            selectedParticipants.insert(member.id)
        }

        haptic(.light)
    }

    func isParticipantSelected(_ member: GroupMember) -> Bool {
        selectedParticipants.contains(member.id)
    }

    func selectSplitOption(_ option: SplitOption) {
        selectedSplitOption = option
        haptic(.light)
    }

    func handle(_ item: KeypadItem) {
        switch item {
        case .number(let value):
            appendAmount(value)

        case .dot:
            appendDot()

        case .submit:
            goToDetails()
        }
    }

    func goToDetails() {
        guard amount != "0" else { return }

        haptic(.medium)
        step = .details
    }

    func goBack() {
        switch step {
        case .amount:
            break
        case .details:
            step = .amount
        case .percentSplit, .randomSplit:
            step = .details
        }
    }

    func addPhoto(_ data: Data) {
        photoItems.append(data)
    }

    func continueFromDetails() -> Expense? {
        switch selectedSplitOption {
        case .equal:
            return makeEqualExpense()

        case .percent:
            step = .percentSplit
            return nil

        case .random:
            step = .randomSplit
            startRandomAnimation()
            return nil
        }
    }

    func makeEqualExpense() -> Expense? {
        guard
            let payer = selectedMemberID,
            let value = normalizedAmount,
            !selectedParticipants.isEmpty
        else {
            return nil
        }

        let share = value / Decimal(selectedParticipants.count)

        return Expense(
            title: normalizedTitle,
            note: normalizedNote,
            photoItems: photoItems,
            amount: value,
            currency: currency,
            paidBy: payer,
            splitMethod: .equal,
            participants: selectedParticipants.map {
                ExpenseParticipant(
                    memberID: $0,
                    share: share
                )
            }
        )
    }

    func makePercentExpense() -> Expense? {
        guard
            let payer = selectedMemberID,
            let value = normalizedAmount,
            isPercentSplitValid
        else {
            return nil
        }

        let participants = members.compactMap { member -> ExpenseParticipant? in
            let raw = percentValues[member.id] ?? ""
            let clean = raw.replacingOccurrences(of: ",", with: ".")

            guard
                let percent = Decimal(string: clean),
                percent > 0
            else {
                return nil
            }

            return ExpenseParticipant(
                memberID: member.id,
                share: value * percent / 100
            )
        }

        guard !participants.isEmpty else {
            return nil
        }

        return Expense(
            title: normalizedTitle,
            note: normalizedNote,
            photoItems: photoItems,
            amount: value,
            currency: currency,
            paidBy: payer,
            splitMethod: .custom,
            participants: participants
        )
    }

    func makeRandomExpense() -> Expense? {
        guard let randomMember = randomFocusedMemberID else {
            return nil
        }

        selectedParticipants = [randomMember]
        return makeEqualExpense()
    }

    func startRandomAnimation() {
        guard !members.isEmpty else { return }

        Task {
            for _ in 0..<34 {
                rouletteAngle += 18
                haptic(.light)

                try? await Task.sleep(for: .milliseconds(46))
            }

            let finalIndex = Int.random(in: 0..<members.count)
            randomFocusedMemberID = members[finalIndex].id

            let count = max(members.count, 1)
            rouletteAngle = 90.0 - Double(finalIndex) * 180.0 / Double(max(count - 1, 1))

            haptic(.heavy)
        }
    }

    private var normalizedAmount: Decimal? {
        Decimal(
            string: amount.replacingOccurrences(of: ",", with: ".")
        )
    }

    private var normalizedTitle: String {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return cleanTitle.isEmpty ? "Новая трата" : cleanTitle
    }

    private var normalizedNote: String {
        note.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private func appendAmount(_ value: String) {
        if amount == "0" {
            amount = value
        } else {
            amount += value
        }
    }

    private func appendDot() {
        guard !amount.contains(".") else { return }
        amount += "."
    }

    private func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
}
