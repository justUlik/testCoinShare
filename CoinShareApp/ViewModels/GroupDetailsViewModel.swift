//
//  GroupDetailsViewModel.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//


import Foundation
import Combine

@MainActor
final class GroupDetailsViewModel: ObservableObject {
    enum Tab {
        case history
        case statistics
    }

    @Published var selectedTab: Tab = .history
    @Published var expenses: [Expense] = []
    @Published var settlementSteps: [SettlementStep] = []
    @Published private(set) var group: CSGroup

    init(group: CSGroup) {
        self.group = group
        rebuildSettlement()
    }

    var membersCountText: String {
        "\(group.members.count) участника"
    }

    var commonAmounts: GroupAmountBlock {
        GroupAmountBlock(
            title: "Общие траты",
            rows: [
                "\(format(totalExpensesAmount)) ₽",
                "200 TRY",
                "40 $"
            ]
        )
    }

    var personalAmounts: GroupAmountBlock {
        GroupAmountBlock(
            title: "Личные траты",
            rows: [
                "\(format(personalExpensesAmount)) ₽",
                "120 TRY",
                "50$"
            ]
        )
    }

    var historySections: [ExpenseHistorySection] {
        guard !expenses.isEmpty else {
            return mockHistorySections
        }

        return [
            ExpenseHistorySection(
                title: "6 января",
                items: expenses.map { expense in
                    ExpenseHistoryItem(
                        expenseID: expense.id,
                        icon: icon(for: expense.category),
                        title: expense.title,
                        subtitle: memberName(expense.paidBy),
                        amount: "\(format(expense.amount)) ₽",
                        category: expense.category
                    )
                }
            )
        ]
    }

    var balances: [GroupBalanceRow] {
        let transfers = DebtCalculator.settlementSteps(
            members: group.members,
            expenses: expenses
        )

        guard !transfers.isEmpty else {
            return [
                GroupBalanceRow(memberName: "Ульяна", amount: "+ 1 200 ₽", isPositive: true),
                GroupBalanceRow(memberName: "Ульяна", amount: "− 7 200 ₽", isPositive: false)
            ]
        }

        return transfers.map {
            GroupBalanceRow(
                memberName: memberName($0.from),
                amount: "− \(format($0.amount)) ₽",
                isPositive: false
            )
        }
    }

    var spenderRows: [GroupSpenderRow] {
        guard !expenses.isEmpty else {
            return [
                GroupSpenderRow(memberName: "Ульяна", amount: "7 200 ₽"),
                GroupSpenderRow(memberName: "Ульяна", amount: "7 200 ₽"),
                GroupSpenderRow(memberName: "Ульяна", amount: "7 200 ₽")
            ]
        }

        let grouped = Dictionary(grouping: expenses, by: \.paidBy)

        return grouped.map { memberID, expenses in
            let total = expenses.reduce(Decimal(0)) { $0 + $1.amount }

            return GroupSpenderRow(
                memberName: memberName(memberID),
                amount: "\(format(total)) ₽"
            )
        }
        .sorted { $0.amount > $1.amount }
    }

    private var totalExpensesAmount: Decimal {
        expenses.reduce(Decimal(0)) { result, expense in
            result + expense.amount
        }
    }

    private var personalExpensesAmount: Decimal {
        totalExpensesAmount
    }

    func selectTab(_ tab: Tab) {
        selectedTab = tab
    }

    func addExpense(_ expense: Expense) {
        expenses.insert(expense, at: 0)
        rebuildSettlement()
    }

    func updateGroup(_ group: CSGroup) {
        self.group = group
        rebuildSettlement()
    }

    func toggleSettlementStep(id: SettlementStep.ID) {
        guard let index = settlementSteps.firstIndex(where: { $0.id == id }) else {
            return
        }

        settlementSteps[index].isCompleted.toggle()

        if settlementSteps[index].isCompleted {
            let completedID = settlementSteps[index].id

            Task {
                try? await Task.sleep(for: .seconds(5))

                await MainActor.run {
                    guard let currentIndex = self.settlementSteps.firstIndex(where: { $0.id == completedID }) else {
                        return
                    }

                    guard self.settlementSteps[currentIndex].isCompleted else {
                        return
                    }

                    self.settlementSteps.remove(at: currentIndex)
                }
            }
        }
    }

    func expense(for item: ExpenseHistoryItem) -> Expense {
        if let expenseID = item.expenseID,
           let existingExpense = expenses.first(where: { $0.id == expenseID }) {
            return existingExpense
        }

        let amountString = item.amount
            .filter { $0.isNumber || $0 == "." || $0 == "," }
            .replacingOccurrences(of: ",", with: ".")

        let amount = Decimal(string: amountString) ?? 0
        let payerID = group.members.first?.id ?? UUID()
        let share = group.members.isEmpty ? amount : amount / Decimal(group.members.count)

        return Expense(
            title: item.title,
            amount: amount,
            currency: "RUB",
            paidBy: payerID,
            splitMethod: .equal,
            participants: group.members.map {
                ExpenseParticipant(
                    memberID: $0.id,
                    share: share
                )
            },
            category: item.category
        )
    }

    private func rebuildSettlement() {
        let transfers = DebtCalculator.settlementSteps(
            members: group.members,
            expenses: expenses
        )

        settlementSteps = transfers.map {
            SettlementStep(
                title: memberName($0.from),
                subtitle: memberName($0.to),
                amount: "\(format($0.amount)) ₽",
                isCompleted: false
            )
        }

        if settlementSteps.isEmpty {
            settlementSteps = [
                SettlementStep(title: "Жора", subtitle: "Маше", amount: "1 200 ₽", isCompleted: false),
                SettlementStep(title: "Жора", subtitle: "Маше", amount: "1 200 ₽", isCompleted: false),
                SettlementStep(title: "Жора", subtitle: "Маше", amount: "1 200 ₽", isCompleted: false),
                SettlementStep(title: "Жора", subtitle: "Маше", amount: "1 200 ₽", isCompleted: false)
            ]
        }
    }

    private func memberName(_ id: UUID) -> String {
        group.members.first { $0.id == id }?.name ?? "Ульяна"
    }

    private func icon(for category: ExpenseCategory) -> String {
        switch category {
        case .food:
            return "takeoutbag.and.cup.and.straw"
        case .transport:
            return "tram.fill"
        case .coffee:
            return "cup.and.saucer.fill"
        case .housing:
            return "house.fill"
        case .other:
            return "circle.fill"
        }
    }

    private func format(_ amount: Decimal) -> String {
        let number = NSDecimalNumber(decimal: amount)

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        formatter.maximumFractionDigits = 0

        return formatter.string(from: number) ?? "\(number)"
    }

    private var mockHistorySections: [ExpenseHistorySection] {
        [
            ExpenseHistorySection(
                title: "6 января",
                items: [
                    ExpenseHistoryItem(
                        icon: "takeoutbag.and.cup.and.straw",
                        title: "Чипсики",
                        subtitle: "Маша",
                        amount: "7 200 ₽",
                        category: .food
                    ),
                    ExpenseHistoryItem(
                        icon: "tram.fill",
                        title: "Проездной",
                        subtitle: "Маша",
                        amount: "7 200 ₽",
                        category: .transport
                    )
                ]
            ),
            ExpenseHistorySection(
                title: "6 января",
                items: [
                    ExpenseHistoryItem(
                        icon: "cup.and.saucer.fill",
                        title: "Кофе",
                        subtitle: "Ульяна",
                        amount: "7 200 ₽",
                        category: .coffee
                    )
                ]
            )
        ]
    }
}
