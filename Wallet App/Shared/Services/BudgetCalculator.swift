import Foundation

nonisolated struct BudgetCalculator {
    /// Expenses in the budget's category during `month`.
    func spending(for budget: Budget, in month: Date, transactions: [Transaction], calendar: Calendar = .current) -> Money {
        let total = transactions
            .filter {
                $0.type == .expense
                    && $0.categoryID == budget.categoryID
                    && calendar.isDate($0.date, equalTo: month, toGranularity: .month)
            }
            .reduce(Int64.zero) { $0 + $1.amount.minorUnits }
        return Money(minorUnits: total, currencyCode: budget.spendingLimit.currencyCode)
    }

    /// Budgets recur monthly from the month they were created in.
    func activeBudgets(_ budgets: [Budget], in month: Date, calendar: Calendar = .current) -> [Budget] {
        guard let monthStart = calendar.dateInterval(of: .month, for: month)?.start else { return [] }
        return budgets.filter { budget in
            let budgetStart = calendar.dateInterval(of: .month, for: budget.month)?.start ?? budget.month
            return budgetStart <= monthStart
        }
    }

    /// Fraction of the limit that is spent; may exceed 1 when over budget.
    func progress(spent: Money, limit: Money) -> Double {
        guard limit.minorUnits > 0 else { return spent.minorUnits > 0 ? 1 : 0 }
        return Double(spent.minorUnits) / Double(limit.minorUnits)
    }

    /// Days left in `month` counting today, or `nil` if `month` isn't the current month.
    func daysRemaining(in month: Date, now: Date, calendar: Calendar = .current) -> Int? {
        guard calendar.isDate(month, equalTo: now, toGranularity: .month),
              let interval = calendar.dateInterval(of: .month, for: now),
              let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: interval.end).day
        else { return nil }
        return days
    }
}
