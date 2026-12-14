import Foundation
import Testing
@testable import Wallet_App

@MainActor
struct HistoryViewModelTests {
    private let transactions = [
        makeTransaction(8_743, category: .groceries, date: TestClock.date(2026, 10, 12, hour: 9), note: "Biedronka"),
        makeTransaction(1_850, category: .transport, date: TestClock.date(2026, 10, 12, hour: 8)),
        makeTransaction(620_000, .income, category: .salary, date: TestClock.date(2026, 10, 11)),
        makeTransaction(4_790, account: .defaultCash, category: .eatingOut, date: TestClock.date(2026, 10, 11))
    ]

    private func makeViewModel(repository: InMemoryTransactionRepository) -> HistoryViewModel {
        HistoryViewModel(
            accountRepository: InMemoryAccountRepository(),
            transactionRepository: repository,
            now: { TestClock.now },
            calendar: TestClock.calendar
        )
    }

    @Test func groupsTransactionsByDayNewestFirst() async {
        let viewModel = makeViewModel(repository: InMemoryTransactionRepository(transactions: transactions))
        await viewModel.load()

        let sections = viewModel.state.sections
        #expect(sections.map(\.header.title) == ["Today", "Yesterday"])
        #expect(sections.map { $0.rows.count } == [2, 2])
        #expect(sections[0].rows.first?.title == "Biedronka")
        #expect(sections[0].header.isTotalPositive == false)
        #expect(sections[1].header.isTotalPositive == true)
    }

    @Test func filtersByTypeAndAccount() async {
        let viewModel = makeViewModel(repository: InMemoryTransactionRepository(transactions: transactions))
        await viewModel.load()

        viewModel.selectTypeFilter(at: HistoryTypeFilter.earned.rawValue)
        #expect(viewModel.state.sections.flatMap(\.rows).count == 1)

        viewModel.selectTypeFilter(at: HistoryTypeFilter.spent.rawValue)
        #expect(viewModel.state.sections.flatMap(\.rows).count == 3)

        // Index 2 = the second account (Cash).
        viewModel.selectAccountFilter(at: 2)
        #expect(viewModel.state.selectedAccountIndex == 2)
        #expect(viewModel.state.sections.flatMap(\.rows).map(\.category) == [.eatingOut])
        #expect(viewModel.state.hasAnyTransactions)
    }

    @Test func deleteRemovesTheTransaction() async throws {
        let repository = InMemoryTransactionRepository(transactions: transactions)
        let viewModel = makeViewModel(repository: repository)
        await viewModel.load()

        try await viewModel.delete(id: transactions[0].id)
        #expect(repository.transactions.count == 3)
        #expect(viewModel.state.sections.flatMap(\.rows).contains { $0.id == transactions[0].id } == false)
    }

    @Test func emptyWalletHasNoSections() async {
        let viewModel = makeViewModel(repository: InMemoryTransactionRepository())
        await viewModel.load()
        #expect(viewModel.state.hasLoaded)
        #expect(viewModel.state.sections.isEmpty)
        #expect(viewModel.state.hasAnyTransactions == false)
    }
}
