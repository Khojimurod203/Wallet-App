import Foundation

struct HomeViewState: Equatable {
    struct AccountCard: Hashable, Identifiable {
        let id: UUID
        let name: String
        let kind: Account.Kind
        let balanceText: String
        let detailText: String
    }

    struct PaymentShare: Hashable {
        let name: String
        let kind: Account.Kind
        let amountText: String
        /// 0…1 share of this month's spending.
        let fraction: Double
    }

    struct MonthSummary: Equatable {
        var monthTitle = ""
        var incomeText = ""
        var expenseText = ""
        var netText = ""
        var isNetNegative = false
        /// Empty when nothing was spent this month.
        var paymentShares: [PaymentShare] = []
    }

    var dateText = ""
    var greeting = ""
    var balanceText = ""
    var accounts: [AccountCard] = []
    var summary = MonthSummary()
    var recentTransactions: [TransactionRowModel] = []
    var hasLoaded = false
    var errorMessage: String?
}
