import Foundation
import Testing
@testable import Wallet_App

@MainActor
struct HomeViewModelTests {
    private let formatter = MoneyFormatter()

    private func makeViewModel(accounts: InMemoryAccountRepository, transactions: [Transaction]) -> HomeViewModel {
        HomeViewModel(
            accountRepository: accounts,
            transactionRepository: InMemoryTransactionRepository(transactions: transactions),
            now: { TestClock.now },
            calendar: TestClock.calendar
        )
    }

    @Test func computesBalancesAndMonthSummary() async {
        // Opening balances: card 2 500,00, cash 640,00.
        let transactions = [
            makeTransaction(620_000, .income, category: .salary, date: TestClock.date(2026, 10, 1)),
            makeTransaction(8_743, category: .groceries, date: TestClock.date(2026, 10, 12)),
            makeTransaction(4_790, account: .defaultCash, category: .eatingOut, date: TestClock.date(2026, 10, 11)),
            makeTransaction(10_000, date: TestClock.date(2026, 9, 20))   // last month: affects balance, not the summary
        ]
        let viewModel = makeViewModel(accounts: InMemoryAccountRepository(), transactions: transactions)
        await viewModel.load()
        let state = viewModel.state

        #expect(state.balanceText == formatter.string(from: pln(250_000 + 64_000 + 620_000 - 8_743 - 4_790 - 10_000)))
        #expect(state.accounts.map(\.balanceText) == [
            formatter.string(from: pln(250_000 + 620_000 - 8_743 - 10_000)),
            formatter.string(from: pln(64_000 - 4_790))
        ])
        #expect(state.summary.incomeText == formatter.string(from: pln(620_000), sign: .always))
        #expect(state.summary.expenseText == formatter.string(from: pln(-13_533), sign: .always))
        #expect(state.summary.isNetNegative == false)
        #expect(state.summary.paymentShares.map(\.kind) == [.card, .cash])
        #expect(abs(state.summary.paymentShares.map(\.fraction).reduce(0, +) - 1) < 0.0001)
        #expect(state.recentTransactions.count == 4)
    }

    @Test func limitsRecentTransactions() async {
        let transactions = (0..<8).map { makeTransaction(100 + Int64($0)) }
        let viewModel = makeViewModel(accounts: InMemoryAccountRepository(), transactions: transactions)
        await viewModel.load()
        #expect(viewModel.state.recentTransactions.count == HomeViewModel.recentLimit)
    }

    @Test func settingCurrentBalanceAdjustsOpeningBalance() async throws {
        let accounts = InMemoryAccountRepository()
        let viewModel = makeViewModel(accounts: accounts, transactions: [makeTransaction(4_790, account: .defaultCash)])
        await viewModel.load()

        let saved = try await viewModel.setCurrentBalance("100,00", for: Account.defaultCash.id)
        #expect(saved)
        // 100,00 now = opening − 47,90 → opening = 147,90
        #expect(accounts.accounts.first { $0.id == Account.defaultCash.id }?.openingBalance == pln(14_790))

        let rejected = try await viewModel.setCurrentBalance("abc", for: Account.defaultCash.id)
        #expect(rejected == false)
    }
}
