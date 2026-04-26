import Foundation

struct ExpenseParticipant: Hashable, Codable {
    let memberID: UUID
    let share: Decimal
}

struct Expense: Identifiable, Hashable, Codable {
    let id: UUID
    let title: String
    let note: String
    let photoItems: [Data]
    let amount: Decimal
    let currency: String
    let paidBy: UUID
    let splitMethod: SplitMethod
    let participants: [ExpenseParticipant]
    let category: ExpenseCategory
    let createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        note: String = "",
        photoItems: [Data] = [],
        amount: Decimal,
        currency: String = "RUB",
        paidBy: UUID,
        splitMethod: SplitMethod = .equal,
        participants: [ExpenseParticipant],
        category: ExpenseCategory = .other,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.note = note
        self.photoItems = photoItems
        self.amount = amount
        self.currency = currency
        self.paidBy = paidBy
        self.splitMethod = splitMethod
        self.participants = participants
        self.category = category
        self.createdAt = createdAt
    }
}
