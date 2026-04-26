//
//  DebtCalculator.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import Foundation

struct DebtTransfer: Hashable {
    let from: UUID
    let to: UUID
    let amount: Decimal
}

enum DebtCalculator {

    static func settlementSteps(
        members: [GroupMember],
        expenses: [Expense]
    ) -> [DebtTransfer] {

        var balances: [UUID: Decimal] = [:]

        for member in members {
            balances[member.id] = 0
        }

        for expense in expenses {

            balances[expense.paidBy, default: 0] += expense.amount

            for participant in expense.participants {
                balances[participant.memberID, default: 0] -= participant.share
            }
        }

        var creditors: [(UUID, Decimal)] = []
        var debtors: [(UUID, Decimal)] = []

        for (id, balance) in balances {

            if balance > 0 {
                creditors.append((id,balance))
            }

            if balance < 0 {
                debtors.append((id,-balance))
            }
        }

        var result: [DebtTransfer] = []

        var c = 0
        var d = 0

        while d < debtors.count && c < creditors.count {

            let debtor = debtors[d]
            let creditor = creditors[c]

            let transfer = min(
                debtor.1,
                creditor.1
            )

            result.append(
                DebtTransfer(
                    from: debtor.0,
                    to: creditor.0,
                    amount: transfer
                )
            )

            debtors[d].1 -= transfer
            creditors[c].1 -= transfer

            if debtors[d].1 == 0 {
                d += 1
            }

            if creditors[c].1 == 0 {
                c += 1
            }
        }

        return result
    }
}
