import Foundation
import Observation

@Observable
final class ReceiptReviewViewModel {
    private(set) var state = ReceiptReviewViewState()

    @ObservationIgnored private let receipt: Receipt
    @ObservationIgnored private let transactionRepository: any TransactionRepository
    @ObservationIgnored private let accountRepository: any AccountRepository
    @ObservationIgnored private let formatter = MoneyFormatter()

    init(receipt: Receipt, transactionRepository: any TransactionRepository, accountRepository: any AccountRepository) {
        self.receipt = receipt
        self.transactionRepository = transactionRepository
        self.accountRepository = accountRepository

        state.store = receipt.store
        state.date = receipt.date
        state.totalText = formatter.editingString(from: receipt.total)
        state.currencySymbol = formatter.currencySymbol(for: receipt.total.currencyCode)
        state.items = receipt.items.map {
            ReceiptReviewViewState.ItemRow(
                id: $0.id,
                name: $0.name,
                amountText: formatter.string(from: $0.amount),
                isDiscount: $0.amount.isNegative,
                isUncertain: $0.confidence < 0.8
            )
        }
        state.itemsTitle = String(localized: "Items (\(receipt.items.count))")
        updateDerivedState()
    }

    func load() async {
        do {
            let accounts = try await accountRepository.fetchAccounts()
            let transactions = try await transactionRepository.fetchTransactions()
            state.accounts = AccountOption.options(accounts: accounts, transactions: transactions, formatter: formatter)
            // Receipts are usually paid by card, so preselect it when available.
            state.selectedAccountID = state.selectedAccountID
                ?? accounts.first(where: { $0.kind == .card })?.id
                ?? accounts.first?.id
            updateDerivedState()
        } catch {
            state.accounts = []
        }
    }

    func setStore(_ store: String) { state.store = store }
    func setDate(_ date: Date) { state.date = date }

    func setTotalText(_ text: String) {
        state.totalText = text
        updateDerivedState()
    }

    func selectCategory(id: UUID) {
        state.selectedCategoryID = id
        updateDerivedState()
    }

    func selectAccount(id: UUID) {
        state.selectedAccountID = id
        updateDerivedState()
    }

    func save() async throws {
        guard state.isSaveEnabled,
              let total = parsedTotal,
              let categoryID = state.selectedCategoryID,
              let accountID = state.selectedAccountID
        else { return }
        let store = state.store.trimmingCharacters(in: .whitespacesAndNewlines)
        var savedReceipt = receipt
        savedReceipt.store = store
        savedReceipt.date = state.date
        savedReceipt.total = total
        try await transactionRepository.save(Transaction(
            id: UUID(),
            amount: total,
            type: .expense,
            accountID: accountID,
            categoryID: categoryID,
            date: state.date,
            note: store,
            receipt: savedReceipt
        ))
    }

    private var parsedTotal: Money? {
        Money(parsing: state.totalText, currencyCode: receipt.total.currencyCode)
    }

    private func updateDerivedState() {
        let total = parsedTotal
        state.isSaveEnabled = (total?.isPositive ?? false) && state.selectedCategoryID != nil && state.selectedAccountID != nil

        let itemsSum = receipt.items.reduce(Money.zero(currencyCode: receipt.total.currencyCode)) { $0 + $1.amount }
        if !receipt.items.isEmpty, let total, itemsSum != total {
            state.mismatchWarning = String(localized: "The items add up to \(formatter.string(from: itemsSum)). Check the total before saving.")
        } else {
            state.mismatchWarning = nil
        }
    }
}
