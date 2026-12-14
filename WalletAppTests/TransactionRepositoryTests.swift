import Foundation
import Testing
@testable import Wallet_App

/// Exercises the Core Data repositories against an in-memory store.
@MainActor
struct TransactionRepositoryTests {
    private let stack = CoreDataStack(inMemory: true)

    @Test func savesFetchesUpdatesAndDeletes() async throws {
        let repository = CoreDataTransactionRepository(stack: stack)
        var older = makeTransaction(1_000, date: TestClock.date(2026, 10, 1))
        let newer = makeTransaction(2_000, .income, category: .salary, date: TestClock.date(2026, 10, 10), note: "Salary")
        older.receipt = Receipt(
            id: UUID(),
            store: "Biedronka",
            date: TestClock.date(2026, 10, 1),
            total: pln(1_000),
            items: [ReceiptItem(id: UUID(), name: "Mleko", amount: pln(1_000), confidence: 1)]
        )

        try await repository.save(older)
        try await repository.save(newer)
        var fetched = try await repository.fetchTransactions()
        #expect(fetched == [newer, older])   // newest first, receipt round-trips

        older.amount = pln(1_500)
        try await repository.save(older)
        fetched = try await repository.fetchTransactions()
        #expect(fetched.count == 2)
        #expect(fetched.last?.amount == pln(1_500))

        try await repository.delete(id: newer.id)
        #expect(try await repository.fetchTransactions() == [older])
    }

    @Test func createsDefaultAccountsOnFirstFetch() async throws {
        let repository = CoreDataAccountRepository(stack: stack)
        let accounts = try await repository.fetchAccounts()
        #expect(accounts.map(\.id) == Account.defaults.map(\.id))

        var cash = try #require(accounts.last)
        cash.openingBalance = pln(64_000)
        try await repository.save(cash)
        #expect(try await repository.fetchAccounts().last?.openingBalance == pln(64_000))
    }

    @Test func budgetsRoundTrip() async throws {
        let repository = CoreDataBudgetRepository(stack: stack)
        let budget = Budget(id: UUID(), categoryID: Category.bills.id, month: TestClock.date(2026, 10, 1), spendingLimit: pln(80_000))
        try await repository.save(budget)
        #expect(try await repository.fetchBudgets() == [budget])
        try await repository.delete(id: budget.id)
        #expect(try await repository.fetchBudgets().isEmpty)
    }
}
