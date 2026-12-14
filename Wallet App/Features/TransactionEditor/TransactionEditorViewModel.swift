import Foundation
import Observation

@Observable
final class TransactionEditorViewModel {
    private(set) var state = TransactionEditorViewState()

    @ObservationIgnored private let transactionRepository: any TransactionRepository
    @ObservationIgnored private let accountRepository: any AccountRepository
    @ObservationIgnored private let existing: Transaction?
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let calendar: Calendar
    @ObservationIgnored private let formatter = MoneyFormatter()
    @ObservationIgnored private let currencyCode: String
    @ObservationIgnored private var input: AmountInput
    @ObservationIgnored private var accountNames: [UUID: String] = [:]

    /// Pass `transaction` to edit it; leave it `nil` to create a new one.
    init(
        transactionRepository: any TransactionRepository,
        accountRepository: any AccountRepository,
        transaction: Transaction? = nil,
        now: @escaping () -> Date = { .now },
        calendar: Calendar = .current
    ) {
        self.transactionRepository = transactionRepository
        self.accountRepository = accountRepository
        self.existing = transaction
        self.now = now
        self.calendar = calendar
        currencyCode = transaction?.amount.currencyCode ?? Money.defaultCurrencyCode

        if let transaction {
            input = AmountInput(money: transaction.amount)
            state.type = transaction.type
            state.selectedCategoryID = transaction.categoryID
            state.selectedAccountID = transaction.accountID
            state.date = transaction.date
            state.note = transaction.note
            state.isEditingExisting = true
        } else {
            input = AmountInput(maxFractionDigits: Money.fractionDigits(for: currencyCode))
            state.selectedCategoryID = Category.expenseCategories.first?.id
            state.date = now()
        }
        refreshDerivedState()
    }

    func load() async {
        do {
            let accounts = try await accountRepository.fetchAccounts()
            let transactions = try await transactionRepository.fetchTransactions()
            accountNames = Dictionary(uniqueKeysWithValues: accounts.map { ($0.id, $0.name) })
            state.accounts = AccountOption.options(accounts: accounts, transactions: transactions, formatter: formatter)
            if state.selectedAccountID == nil || !accounts.contains(where: { $0.id == state.selectedAccountID }) {
                state.selectedAccountID = accounts.first?.id
            }
            refreshDerivedState()
        } catch {
            state.accounts = []
        }
    }

    func setType(_ type: TransactionType) {
        guard type != state.type else { return }
        state.type = type
        // Expense and income have different category sets.
        let categories = Category.categories(for: type)
        if !categories.contains(where: { $0.id == state.selectedCategoryID }) {
            state.selectedCategoryID = categories.first?.id
        }
        refreshDerivedState()
    }

    func press(_ key: NumericKey) {
        input.press(key)
        refreshDerivedState()
    }

    func selectCategory(id: UUID) {
        state.selectedCategoryID = id
        refreshDerivedState()
    }

    func selectAccount(id: UUID) {
        state.selectedAccountID = id
        refreshDerivedState()
    }

    func setDate(_ date: Date) {
        state.date = date
        refreshDerivedState()
    }

    func setNote(_ note: String) {
        state.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var amount: Money { input.money(currencyCode: currencyCode) }

    /// Saves the transaction. Only call when `state.isSaveEnabled` is true.
    func save() async throws {
        guard state.isSaveEnabled,
              let categoryID = state.selectedCategoryID,
              let accountID = state.selectedAccountID
        else { return }
        let transaction = Transaction(
            id: existing?.id ?? UUID(),
            amount: amount,
            type: state.type,
            accountID: accountID,
            categoryID: categoryID,
            date: state.date,
            note: state.note,
            receipt: existing?.receipt
        )
        try await transactionRepository.save(transaction)
    }

    func delete() async throws {
        guard let existing else { return }
        try await transactionRepository.delete(id: existing.id)
    }

    private func refreshDerivedState() {
        let amount = self.amount
        let signed = state.type == .expense ? -amount : amount
        let style = Decimal.FormatStyle.Currency(code: currencyCode)
            .precision(.fractionLength(input.displayedFractionDigits))
            .sign(strategy: .always())
        state.amountText = signed.decimalValue.formatted(style)
        state.isAmountZero = amount.isZero
        state.categories = Category.categories(for: state.type)

        let categoryName = state.selectedCategoryID.map { Category.with(id: $0).name }
        let accountName = state.selectedAccountID.flatMap { accountNames[$0] }
        let day = TransactionDateFormatter.shortDay(for: state.date, now: now(), calendar: calendar)
        state.detailText = [categoryName, accountName, day].compactMap { $0 }.joined(separator: " · ")

        state.title = state.isEditingExisting ? String(localized: "Edit transaction") : String(localized: "New transaction")
        state.saveTitle = state.type == .expense ? String(localized: "Save expense") : String(localized: "Save income")
        state.isSaveEnabled = amount.isPositive && state.selectedCategoryID != nil && state.selectedAccountID != nil
    }
}
