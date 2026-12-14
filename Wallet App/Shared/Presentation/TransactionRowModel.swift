import Foundation

/// Display-ready data for one transaction row (Home recent list, History).
nonisolated struct TransactionRowModel: Hashable, Identifiable, Sendable {
    let id: UUID
    let title: String
    let subtitle: String
    let amountText: String
    let isIncome: Bool
    let category: Category
}

extension TransactionRowModel {
    init(
        transaction: Transaction,
        accountsByID: [UUID: Account],
        formatter: MoneyFormatter,
        showsDate: Bool,
        now: Date,
        calendar: Calendar
    ) {
        let category = Category.with(id: transaction.categoryID)
        let store = transaction.receipt?.store.trimmingCharacters(in: .whitespaces) ?? ""
        let note = transaction.note.trimmingCharacters(in: .whitespaces)
        var details = [category.name, accountsByID[transaction.accountID]?.name ?? String(localized: "Deleted account")]
        if showsDate {
            details.append(TransactionDateFormatter.shortDay(for: transaction.date, now: now, calendar: calendar))
        }
        if let itemCount = transaction.receipt?.items.count, itemCount > 0 {
            details.append(String(localized: "\(itemCount) items"))
        }

        self.init(
            id: transaction.id,
            title: !note.isEmpty ? note : (!store.isEmpty ? store : category.name),
            subtitle: details.joined(separator: " · "),
            amountText: formatter.string(from: transaction.signedAmount, sign: .always),
            isIncome: transaction.type == .income,
            category: category
        )
    }
}
