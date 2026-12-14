import Foundation

nonisolated struct Category: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var name: String
    var symbolName: String
    var type: TransactionType
}

extension Category {
    nonisolated static let groceries = Category(id: .stable(group: 1, index: 1), name: String(localized: "Groceries"), symbolName: "cart", type: .expense)
    nonisolated static let transport = Category(id: .stable(group: 1, index: 2), name: String(localized: "Transport"), symbolName: "tram", type: .expense)
    nonisolated static let eatingOut = Category(id: .stable(group: 1, index: 3), name: String(localized: "Eating out"), symbolName: "fork.knife", type: .expense)
    nonisolated static let bills = Category(id: .stable(group: 1, index: 4), name: String(localized: "Bills"), symbolName: "doc.text", type: .expense)
    nonisolated static let shopping = Category(id: .stable(group: 1, index: 5), name: String(localized: "Shopping"), symbolName: "bag", type: .expense)
    nonisolated static let health = Category(id: .stable(group: 1, index: 6), name: String(localized: "Health"), symbolName: "cross.case", type: .expense)
    nonisolated static let fun = Category(id: .stable(group: 1, index: 7), name: String(localized: "Fun"), symbolName: "gamecontroller", type: .expense)
    nonisolated static let otherExpense = Category(id: .stable(group: 1, index: 8), name: String(localized: "Other"), symbolName: "ellipsis.circle", type: .expense)

    nonisolated static let salary = Category(id: .stable(group: 2, index: 1), name: String(localized: "Salary"), symbolName: "briefcase", type: .income)
    nonisolated static let gift = Category(id: .stable(group: 2, index: 2), name: String(localized: "Gift"), symbolName: "gift", type: .income)
    nonisolated static let refund = Category(id: .stable(group: 2, index: 3), name: String(localized: "Refund"), symbolName: "arrow.uturn.backward", type: .income)
    nonisolated static let otherIncome = Category(id: .stable(group: 2, index: 4), name: String(localized: "Other income"), symbolName: "plus.circle", type: .income)

    nonisolated static let expenseCategories = [groceries, transport, eatingOut, bills, shopping, health, fun, otherExpense]
    nonisolated static let incomeCategories = [salary, gift, refund, otherIncome]
    nonisolated static let all = expenseCategories + incomeCategories

    nonisolated static func categories(for type: TransactionType) -> [Category] {
        type == .expense ? expenseCategories : incomeCategories
    }

    /// Looks up a built-in category, falling back to "Other" for unknown identifiers.
    nonisolated static func with(id: UUID) -> Category {
        all.first { $0.id == id } ?? otherExpense
    }
}
