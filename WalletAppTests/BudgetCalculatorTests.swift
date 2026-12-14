import Foundation
import Testing
@testable import Wallet_App

struct BudgetCalculatorTests {
    private let calculator = BudgetCalculator()
    private let calendar = TestClock.calendar
    private let october = TestClock.date(2026, 10, 1)

    @Test func spendingCountsOnlyMatchingExpensesInTheMonth() {
        let budget = Budget(id: UUID(), categoryID: Category.groceries.id, month: october, spendingLimit: pln(150_000))
        let transactions = [
            makeTransaction(8_743, category: .groceries, date: TestClock.date(2026, 10, 12)),
            makeTransaction(1_000, category: .groceries, date: TestClock.date(2026, 10, 31, hour: 23)),
            makeTransaction(5_000, category: .groceries, date: TestClock.date(2026, 9, 30)),   // previous month
            makeTransaction(2_000, category: .transport, date: TestClock.date(2026, 10, 5)),   // other category
            makeTransaction(9_999, .income, category: .groceries, date: TestClock.date(2026, 10, 5)) // income
        ]
        #expect(calculator.spending(for: budget, in: october, transactions: transactions, calendar: calendar) == pln(9_743))
    }

    @Test func budgetsRecurFromTheirStartMonth() {
        let fromSeptember = Budget(id: UUID(), categoryID: Category.bills.id, month: TestClock.date(2026, 9, 1), spendingLimit: pln(80_000))
        let fromNovember = Budget(id: UUID(), categoryID: Category.fun.id, month: TestClock.date(2026, 11, 1), spendingLimit: pln(20_000))
        let active = calculator.activeBudgets([fromSeptember, fromNovember], in: october, calendar: calendar)
        #expect(active == [fromSeptember])
    }

    @Test func progressHandlesZeroLimits() {
        #expect(calculator.progress(spent: pln(50), limit: pln(100)) == 0.5)
        #expect(calculator.progress(spent: pln(150), limit: pln(100)) == 1.5)
        #expect(calculator.progress(spent: pln(0), limit: pln(0)) == 0)
    }

    @Test func daysRemainingOnlyForTheCurrentMonth() {
        // 12 October → 12…31 inclusive.
        #expect(calculator.daysRemaining(in: october, now: TestClock.now, calendar: calendar) == 20)
        #expect(calculator.daysRemaining(in: TestClock.date(2026, 9, 1), now: TestClock.now, calendar: calendar) == nil)
    }
}
