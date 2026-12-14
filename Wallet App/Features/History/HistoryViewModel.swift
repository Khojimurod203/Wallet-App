import Foundation
import Observation

@Observable
final class HistoryViewModel {
    private(set) var state = HistoryViewState()

    @ObservationIgnored private let accountRepository: any AccountRepository
    @ObservationIgnored private let transactionRepository: any TransactionRepository
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let calendar: Calendar
    @ObservationIgnored private let formatter = MoneyFormatter()
    @ObservationIgnored private var accounts: [Account] = []
    @ObservationIgnored private var transactions: [Transaction] = []
    @ObservationIgnored private var typeFilter = HistoryTypeFilter.all
    /// `nil` means all accounts.
    @ObservationIgnored private var accountFilter: UUID?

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
            if let accountFilter, !accounts.contains(where: { $0.id == accountFilter }) {
                self.accountFilter = nil
            }
            rebuildState()
        } catch {
            state.errorMessage = String(localized: "Couldn't load transactions: \(error.localizedDescription)")
        }
    }

    func selectTypeFilter(at index: Int) {
        guard let filter = HistoryTypeFilter(rawValue: index) else { return }
        typeFilter = filter
        rebuildState()
    }

    /// Index 0 is "All accounts"; the rest follow the account order.
    func selectAccountFilter(at index: Int) {
        accountFilter = index > 0 && accounts.indices.contains(index - 1) ? accounts[index - 1].id : nil
        rebuildState()
    }

    func transaction(id: UUID) -> Transaction? {
        transactions.first { $0.id == id }
    }

    func delete(id: UUID) async throws {
        try await transactionRepository.delete(id: id)
        transactions.removeAll { $0.id == id }
        rebuildState()
    }

    private func rebuildState() {
        let today = now()
        let accountsByID = Dictionary(uniqueKeysWithValues: accounts.map { ($0.id, $0) })
        let filtered = transactions
            .filter { typeFilter.includes($0) && (accountFilter == nil || $0.accountID == accountFilter) }
            .sorted { $0.date > $1.date }
        let byDay = Dictionary(grouping: filtered) { calendar.startOfDay(for: $0.date) }

        let sections = byDay.keys.sorted(by: >).map { day in
            let dayTransactions = byDay[day] ?? []
            let currencyCode = dayTransactions.first?.amount.currencyCode ?? Money.defaultCurrencyCode
            let total = dayTransactions.reduce(Money.zero(currencyCode: currencyCode)) { $0 + $1.signedAmount }
            return HistoryViewState.Section(
                header: HistoryViewState.SectionHeader(
                    id: day,
                    title: TransactionDateFormatter.dayTitle(for: day, now: today, calendar: calendar),
                    totalText: formatter.string(from: total, sign: .always),
                    isTotalPositive: total.isPositive
                ),
                rows: dayTransactions.map {
                    TransactionRowModel(transaction: $0, accountsByID: accountsByID, formatter: formatter, showsDate: false, now: today, calendar: calendar)
                }
            )
        }

        state = HistoryViewState(
            selectedTypeIndex: typeFilter.rawValue,
            accountFilterTitles: [String(localized: "All accounts")] + accounts.map(\.name),
            selectedAccountIndex: accountFilter.flatMap { id in accounts.firstIndex { $0.id == id }.map { $0 + 1 } } ?? 0,
            sections: sections,
            hasLoaded: true,
            hasAnyTransactions: !transactions.isEmpty,
            errorMessage: nil
        )
    }
}
