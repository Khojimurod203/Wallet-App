import Foundation

enum HistoryTypeFilter: Int, CaseIterable {
    case all, spent, earned

    var title: String {
        switch self {
        case .all: String(localized: "All")
        case .spent: String(localized: "Spent")
        case .earned: String(localized: "Earned")
        }
    }

    func includes(_ transaction: Transaction) -> Bool {
        switch self {
        case .all: true
        case .spent: transaction.type == .expense
        case .earned: transaction.type == .income
        }
    }
}

struct HistoryViewState: Equatable {
    nonisolated struct SectionHeader: Hashable, Identifiable, Sendable {
        /// Start of the day the section covers.
        let id: Date
        let title: String
        let totalText: String
        let isTotalPositive: Bool
    }

    struct Section: Equatable {
        let header: SectionHeader
        let rows: [TransactionRowModel]
    }

    var typeFilterTitles = HistoryTypeFilter.allCases.map(\.title)
    var selectedTypeIndex = 0
    /// "All accounts" followed by each account name.
    var accountFilterTitles: [String] = []
    var selectedAccountIndex = 0
    var sections: [Section] = []
    var hasLoaded = false
    var hasAnyTransactions = false
    var errorMessage: String?
}
