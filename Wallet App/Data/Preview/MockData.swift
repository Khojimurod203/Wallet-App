import Foundation

/// Sample data and in-memory repositories for tests and previews.
enum MockData {
    static let accounts = [
        Account(id: Account.defaultCard.id, name: "Card", kind: .card, openingBalance: Money(minorUnits: 250_000, currencyCode: "PLN")),
        Account(id: Account.defaultCash.id, name: "Cash", kind: .cash, openingBalance: Money(minorUnits: 64_000, currencyCode: "PLN"))
    ]

    static func transactions(now: Date = .now, calendar: Calendar = .current) -> [Transaction] {
        func daysAgo(_ days: Int) -> Date { calendar.date(byAdding: .day, value: -days, to: now) ?? now }
        func pln(_ minor: Int64) -> Money { Money(minorUnits: minor, currencyCode: "PLN") }
        return [
            Transaction(id: UUID(), amount: pln(8_743), type: .expense, accountID: Account.defaultCard.id, categoryID: Category.groceries.id, date: now, note: "Biedronka", receipt: nil),
            Transaction(id: UUID(), amount: pln(1_850), type: .expense, accountID: Account.defaultCard.id, categoryID: Category.transport.id, date: now, note: "ZTM Warszawa", receipt: nil),
            Transaction(id: UUID(), amount: pln(620_000), type: .income, accountID: Account.defaultCard.id, categoryID: Category.salary.id, date: daysAgo(1), note: "Salary", receipt: nil),
            Transaction(id: UUID(), amount: pln(4_790), type: .expense, accountID: Account.defaultCash.id, categoryID: Category.eatingOut.id, date: daysAgo(1), note: "Café Relaks", receipt: nil)
        ]
    }
}

final class InMemoryAccountRepository: AccountRepository {
    var accounts: [Account]
    init(accounts: [Account] = MockData.accounts) { self.accounts = accounts }

    func fetchAccounts() async throws -> [Account] { accounts }
    func save(_ account: Account) async throws {
        if let index = accounts.firstIndex(where: { $0.id == account.id }) { accounts[index] = account } else { accounts.append(account) }
    }
    func delete(id: UUID) async throws { accounts.removeAll { $0.id == id } }
}

final class InMemoryTransactionRepository: TransactionRepository {
    var transactions: [Transaction]
    init(transactions: [Transaction] = []) { self.transactions = transactions }

    func fetchTransactions() async throws -> [Transaction] { transactions.sorted { $0.date > $1.date } }
    func save(_ transaction: Transaction) async throws {
        if let index = transactions.firstIndex(where: { $0.id == transaction.id }) { transactions[index] = transaction } else { transactions.append(transaction) }
    }
    func delete(id: UUID) async throws { transactions.removeAll { $0.id == id } }
}

final class InMemoryBudgetRepository: BudgetRepository {
    var budgets: [Budget]
    init(budgets: [Budget] = []) { self.budgets = budgets }

    func fetchBudgets() async throws -> [Budget] { budgets }
    func save(_ budget: Budget) async throws {
        if let index = budgets.firstIndex(where: { $0.id == budget.id }) { budgets[index] = budget } else { budgets.append(budget) }
    }
    func delete(id: UUID) async throws { budgets.removeAll { $0.id == id } }
}
