import Foundation
import Testing
@testable import Wallet_App

@MainActor
struct TransactionEditorViewModelTests {
    private func makeViewModel(
        repository: InMemoryTransactionRepository? = nil,
        transaction: Transaction? = nil
    ) async -> TransactionEditorViewModel {
        let viewModel = TransactionEditorViewModel(
            transactionRepository: repository ?? InMemoryTransactionRepository(),
            accountRepository: InMemoryAccountRepository(),
            transaction: transaction,
            now: { TestClock.now },
            calendar: TestClock.calendar
        )
        await viewModel.load()
        return viewModel
    }

    @Test func keypadBuildsTheAmount() async {
        let viewModel = await makeViewModel()
        for key: NumericKey in [.digit(0), .digit(2), .digit(4), .decimalSeparator, .digit(9), .digit(0), .digit(5)] {
            viewModel.press(key)
        }
        // Leading zero dropped, third fraction digit ignored.
        #expect(viewModel.amount == pln(2_490))

        viewModel.press(.delete)
        viewModel.press(.delete)
        #expect(viewModel.amount == pln(2_400))
        viewModel.press(.delete)   // removes the separator
        viewModel.press(.digit(1))
        #expect(viewModel.amount == pln(24_100))
    }

    @Test func saveIsDisabledUntilThereIsAnAmount() async {
        let viewModel = await makeViewModel()
        #expect(viewModel.state.isSaveEnabled == false)
        #expect(viewModel.state.selectedAccountID == Account.defaultCard.id)
        viewModel.press(.digit(5))
        #expect(viewModel.state.isSaveEnabled)
    }

    @Test func savesANewExpense() async throws {
        let repository = InMemoryTransactionRepository()
        let viewModel = await makeViewModel(repository: repository)
        viewModel.press(.digit(1))
        viewModel.press(.digit(2))
        viewModel.selectCategory(id: Category.transport.id)
        viewModel.selectAccount(id: Account.defaultCash.id)
        viewModel.setNote("  Bus ticket ")
        try await viewModel.save()

        let saved = try #require(repository.transactions.first)
        #expect(saved.amount == pln(1_200))
        #expect(saved.type == .expense)
        #expect(saved.categoryID == Category.transport.id)
        #expect(saved.accountID == Account.defaultCash.id)
        #expect(saved.note == "Bus ticket")
    }

    @Test func switchingTypeResetsTheCategory() async {
        let viewModel = await makeViewModel()
        viewModel.setType(.income)
        #expect(viewModel.state.categories == Category.incomeCategories)
        #expect(viewModel.state.selectedCategoryID == Category.incomeCategories.first?.id)
        #expect(viewModel.state.saveTitle == "Save income")
    }

    @Test func editingKeepsIdentityAndReceipt() async throws {
        var original = makeTransaction(8_743, category: .groceries, note: "Biedronka")
        original.receipt = Receipt(id: UUID(), store: "Biedronka", date: TestClock.now, total: pln(8_743), items: [])
        let repository = InMemoryTransactionRepository(transactions: [original])
        let viewModel = await makeViewModel(repository: repository, transaction: original)
        #expect(viewModel.amount == pln(8_743))
        #expect(viewModel.state.isEditingExisting)

        viewModel.press(.delete)
        try await viewModel.save()
        #expect(repository.transactions.count == 1)
        #expect(repository.transactions.first?.id == original.id)
        #expect(repository.transactions.first?.amount == pln(8_740))
        #expect(repository.transactions.first?.receipt == original.receipt)

        try await viewModel.delete()
        #expect(repository.transactions.isEmpty)
    }
}
