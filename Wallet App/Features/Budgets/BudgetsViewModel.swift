import Foundation
import Observation

@Observable
final class BudgetsViewModel {
    /// Share of the limit after which a budget shows how much is left.
    static let warningThreshold = 0.85

    private(set) var state = BudgetsViewState()
    /// First day of the month on screen.
    @ObservationIgnored private(set) var month: Date

    @ObservationIgnored private let budgetRepository: any BudgetRepository
    @ObservationIgnored private let transactionRepository: any TransactionRepository
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let calendar: Calendar
    @ObservationIgnored private let formatter = MoneyFormatter()
    @ObservationIgnored private let calculator = BudgetCalculator()
    @ObservationIgnored private var budgets: [Budget] = []
    @ObservationIgnored private var transactions: [Transaction] = []

    init(
        budgetRepository: any BudgetRepository,
        transactionRepository: any TransactionRepository,
        now: @escaping () -> Date = { .now },
        calendar: Calendar = .current
    ) {
        self.budgetRepository = budgetRepository
        self.transactionRepository = transactionRepository
        self.now = now
        self.calendar = calendar
        let today = now()
        month = calendar.dateInterval(of: .month, for: today)?.start ?? today
        observeWalletChanges(self) { await $0.load() }
    }

    func load() async {
        do {
            budgets = try await budgetRepository.fetchBudgets()
            transactions = try await transactionRepository.fetchTransactions()
            rebuildState()
        } catch {
            state.errorMessage = String(localized: "Couldn't load budgets: \(error.localizedDescription)")
        }
    }

    func showPreviousMonth() { moveMonth(by: -1) }
    func showNextMonth() { moveMonth(by: 1) }

    func budget(id: UUID) -> Budget? {
        budgets.first { $0.id == id }
    }

    /// Categories that already have a budget; each category can have only one.
    var budgetedCategoryIDs: Set<UUID> {
        Set(budgets.map(\.categoryID))
    }

    private func moveMonth(by value: Int) {
        guard let newMonth = calendar.date(byAdding: .month, value: value, to: month) else { return }
        month = newMonth
        rebuildState()
    }

    private func rebuildState() {
        let active = calculator.activeBudgets(budgets, in: month, calendar: calendar)
            .sorted { Category.with(id: $0.categoryID).name.localizedStandardCompare(Category.with(id: $1.categoryID).name) == .orderedAscending }

        let rows = active.map { budget -> BudgetsViewState.Row in
            let spent = calculator.spending(for: budget, in: month, transactions: transactions, calendar: calendar)
            let progress = calculator.progress(spent: spent, limit: budget.spendingLimit)
            let remaining = budget.spendingLimit - spent
            let detail: String? = if remaining.isNegative {
                String(localized: "Over by \(formatter.string(from: remaining.absolute))")
            } else if progress >= Self.warningThreshold {
                String(localized: "\(formatter.string(from: remaining)) left")
            } else {
                nil
            }
            return BudgetsViewState.Row(
                id: budget.id,
                category: Category.with(id: budget.categoryID),
                amountText: "\(formatter.wholeNumberString(from: spent))  /  \(formatter.wholeNumberString(from: budget.spendingLimit))",
                progress: min(progress, 1),
                detailText: detail,
                isOverBudget: remaining.isNegative
            )
        }

        state = BudgetsViewState(
            monthTitle: TransactionDateFormatter.monthTitle(for: month, now: now(), calendar: calendar),
            summary: makeSummary(for: active),
            rows: rows,
            canAddBudget: budgetedCategoryIDs.count < Category.expenseCategories.count,
            hasLoaded: true,
            errorMessage: nil
        )
    }

    private func makeSummary(for active: [Budget]) -> BudgetsViewState.Summary? {
        guard let currencyCode = active.first?.spendingLimit.currencyCode else { return nil }
        let limit = active.reduce(Money.zero(currencyCode: currencyCode)) { $0 + $1.spendingLimit }
        let spent = active.reduce(Money.zero(currencyCode: currencyCode)) {
            $0 + calculator.spending(for: $1, in: month, transactions: transactions, calendar: calendar)
        }
        let remaining = limit - spent
        let progress = calculator.progress(spent: spent, limit: limit)

        var remainingText = remaining.isNegative
            ? String(localized: "Over by \(formatter.string(from: remaining.absolute))")
            : String(localized: "\(formatter.string(from: remaining)) left")
        if let days = calculator.daysRemaining(in: month, now: now(), calendar: calendar) {
            remainingText += " · " + String(localized: "\(days) days")
        }

        return BudgetsViewState.Summary(
            limitText: String(localized: "Spent of \(formatter.string(from: limit))"),
            spentText: formatter.string(from: spent),
            remainingText: remainingText,
            progress: min(progress, 1),
            percentText: (progress).formatted(.percent.precision(.fractionLength(0))),
            isOverBudget: remaining.isNegative
        )
    }
}
