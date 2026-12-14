import Foundation

nonisolated struct BalanceCalculator {
    struct MonthSummary: Equatable {
        var income: Money
        var expenses: Money
        var expensesByAccount: [UUID: Money]
        var net: Money { income - expenses }
    }

    func balance(of account: Account, transactions: [Transaction]) -> Money {
        transactions
            .filter { $0.accountID == account.id }
            .reduce(account.openingBalance) { $0 + $1.signedAmount }
    }

    func totalBalance(of accounts: [Account], transactions: [Transaction], currencyCode: String = Money.defaultCurrencyCode) -> Money {
        accounts.reduce(Money.zero(currencyCode: currencyCode)) { $0 + balance(of: $1, transactions: transactions) }
    }

    /// The opening balance that makes the account's balance equal `target` today.
    func openingBalance(for account: Account, reaching target: Money, transactions: [Transaction]) -> Money {
        let movements = transactions
            .filter { $0.accountID == account.id }
            .reduce(Money.zero(currencyCode: target.currencyCode)) { $0 + $1.signedAmount }
        return target - movements
    }

    func monthSummary(for month: Date, transactions: [Transaction], currencyCode: String = Money.defaultCurrencyCode, calendar: Calendar = .current) -> MonthSummary {
        var summary = MonthSummary(income: .zero(currencyCode: currencyCode), expenses: .zero(currencyCode: currencyCode), expensesByAccount: [:])
        for transaction in transactions where calendar.isDate(transaction.date, equalTo: month, toGranularity: .month) {
            switch transaction.type {
            case .income:
                summary.income += transaction.amount
            case .expense:
                summary.expenses += transaction.amount
                summary.expensesByAccount[transaction.accountID, default: .zero(currencyCode: currencyCode)] += transaction.amount
            }
        }
        return summary
    }
}
