import Foundation

nonisolated struct Transaction: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var amount: Money
    var type: TransactionType
    var accountID: UUID
    var categoryID: UUID
    var date: Date
    var note: String
    var receipt: Receipt?
}

extension Transaction {
    /// The amount with its effect on the balance: positive for income, negative for expenses.
    nonisolated var signedAmount: Money {
        type == .income ? amount : -amount
    }
}
