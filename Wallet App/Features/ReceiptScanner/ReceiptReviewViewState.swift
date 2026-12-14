import Foundation

struct ReceiptReviewViewState: Equatable {
    struct ItemRow: Hashable, Identifiable {
        let id: UUID
        let name: String
        let amountText: String
        let isDiscount: Bool
        /// The parser wasn't sure it read this line correctly.
        let isUncertain: Bool
    }

    var store = ""
    var date = Date.now
    var totalText = ""
    var currencySymbol = ""
    var items: [ItemRow] = []
    var itemsTitle = ""
    /// Shown when the items don't add up to the total.
    var mismatchWarning: String?
    var categories = Category.expenseCategories
    var selectedCategoryID: UUID? = Category.groceries.id
    var accounts: [AccountOption] = []
    var selectedAccountID: UUID?
    var isSaveEnabled = false
}
