import Foundation
import Observation

@Observable
final class HomeViewModel {
    private(set) var state = HomeViewState()

    @ObservationIgnored private let accountRepository: any AccountRepository
    @ObservationIgnored private let transactionRepository: any TransactionRepository
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let calendar: Calendar
    @ObservationIgnored private let formatter = MoneyFormatter()
    @ObservationIgnored private let calculator = BalanceCalculator()
    @ObservationIgnored private var accounts: [Account] = []
    @ObservationIgnored private var transactions: [Transaction] = []

    static let recentLimit = 5

    init(
        accountRepository: any AccountRepository,
        transactionRepository: any TransactionRepository,
        now: @escaping () -> Date = { .now },
        calendar: Calendar = .current
    ) {
        self.accountRepository = accountRepository
        self.transactionRepository = transactionRepository
        self.now = now
        self.calendar = calendar
        observeWalletChanges(self) { await $0.load() }
    }

    func load() async {
        do {
            accounts = try await accountRepository.fetchAccounts()
            transactions = try await transactionRepository.fetchTransactions()
            state = makeState()
        } catch {
            state.errorMessage = String(localized: "Couldn't load your wallet: \(error.localizedDescription)")
        }
    }

    func transaction(id: UUID) -> Transaction? {
        transactions.first { $0.id == id }
    }

    /// The account's current balance as editable text, e.g. "8412,6".
    func editableBalance(for accountID: UUID) -> String {
        guard let account = accounts.first(where: { $0.id == accountID }) else { return "" }
        return formatter.editingString(from: calculator.balance(of: account, transactions: transactions))
    }

    /// Adjusts the account's opening balance so its current balance matches what the user counted.
    /// Returns `false` when the text isn't a valid amount.
    func setCurrentBalance(_ text: String, for accountID: UUID) async throws -> Bool {
        guard var account = accounts.first(where: { $0.id == accountID }),
              let target = Money(parsing: text, currencyCode: account.openingBalance.currencyCode)
        else { return false }
        account.openingBalance = calculator.openingBalance(for: account, reaching: target, transactions: transactions)
        try await accountRepository.save(account)
        return true
    }

    private func makeState() -> HomeViewState {
        let today = now()
        let currencyCode = accounts.first?.openingBalance.currencyCode ?? Money.defaultCurrencyCode
        let month = calculator.monthSummary(for: today, transactions: transactions, currencyCode: currencyCode, calendar: calendar)
        let accountsByID = Dictionary(uniqueKeysWithValues: accounts.map { ($0.id, $0) })

        let accountCards = accounts.map { account in
            let spent = month.expensesByAccount[account.id] ?? .zero(currencyCode: currencyCode)
            return HomeViewState.AccountCard(
                id: account.id,
                name: account.name,
                kind: account.kind,
                balanceText: formatter.string(from: calculator.balance(of: account, transactions: transactions)),
                detailText: spent.isZero
                    ? String(localized: "Nothing spent this month")
                    : String(localized: "\(formatter.string(from: spent)) out this month")
            )
        }

        var summary = HomeViewState.MonthSummary(
            monthTitle: TransactionDateFormatter.monthTitle(for: today, now: today, calendar: calendar),
            incomeText: formatter.string(from: month.income, sign: .always),
            expenseText: formatter.string(from: -month.expenses, sign: .always),
            netText: String(localized: "Net \(formatter.string(from: month.net, sign: .always))"),
            isNetNegative: month.net.isNegative
        )
        if month.expenses.isPositive {
            summary.paymentShares = accounts.compactMap { account in
                guard let spent = month.expensesByAccount[account.id], spent.isPositive else { return nil }
                return HomeViewState.PaymentShare(
                    name: account.name,
                    kind: account.kind,
                    amountText: formatter.string(from: spent),
                    fraction: Double(spent.minorUnits) / Double(month.expenses.minorUnits)
                )
            }
        }

        return HomeViewState(
            dateText: TransactionDateFormatter.longDay(for: today, calendar: calendar),
            greeting: greeting(for: today),
            balanceText: formatter.string(from: calculator.totalBalance(of: accounts, transactions: transactions, currencyCode: currencyCode)),
            accounts: accountCards,
            summary: summary,
            recentTransactions: transactions.prefix(Self.recentLimit).map {
                TransactionRowModel(transaction: $0, accountsByID: accountsByID, formatter: formatter, showsDate: true, now: today, calendar: calendar)
            },
            hasLoaded: true,
            errorMessage: nil
        )
    }

    private func greeting(for date: Date) -> String {
        switch calendar.component(.hour, from: date) {
        case 5..<12: String(localized: "Good morning")
        case 12..<18: String(localized: "Good afternoon")
        default: String(localized: "Good evening")
        }
    }
}
