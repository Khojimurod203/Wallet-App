import Foundation

struct BudgetsViewState: Equatable {
    struct Summary: Equatable {
        /// "Spent of 4 000,00 zł"
        let limitText: String
        let spentText: String
        /// "1 052,85 zł left · 19 days" or "Over by 130,00 zł"
        let remainingText: String
        /// 0…1 for the ring.
        let progress: Double
        let percentText: String
        let isOverBudget: Bool
    }

    struct Row: Hashable, Identifiable {
        /// The budget's identifier.
        let id: UUID
        let category: Category
        /// "1 238 / 1 500"
        let amountText: String
        /// 0…1 for the progress bar.
        let progress: Double
        /// Shown when close to or over the limit.
        let detailText: String?
        let isOverBudget: Bool
    }

    var monthTitle = ""
    var summary: Summary?
    var rows: [Row] = []
    var canAddBudget = true
    var hasLoaded = false
    var errorMessage: String?
}
