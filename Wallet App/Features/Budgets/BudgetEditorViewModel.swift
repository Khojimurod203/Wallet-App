import Foundation
import Observation

struct BudgetEditorViewState: Equatable {
    var title = ""
    var categories: [Category] = []
    var selectedCategoryID: UUID?
    var limitText = ""
    var currencySymbol = ""
    var footnote = ""
    var isSaveEnabled = false
    var isEditingExisting = false
}

@Observable
final class BudgetEditorViewModel {
    private(set) var state = BudgetEditorViewState()

    @ObservationIgnored private let budgetRepository: any BudgetRepository
    @ObservationIgnored private let existing: Budget?
    @ObservationIgnored private let month: Date
    @ObservationIgnored private let currencyCode: String

    /// - Parameters:
    ///   - budget: The budget to edit, or `nil` to create one.
    ///   - month: The month a new budget starts in.
    ///   - budgetedCategoryIDs: Categories that already have a budget and can't get another.
    init(
        budgetRepository: any BudgetRepository,
        budget: Budget? = nil,
        month: Date,
        budgetedCategoryIDs: Set<UUID>,
        calendar: Calendar = .current
    ) {
        self.budgetRepository = budgetRepository
        self.existing = budget
        self.month = budget?.month ?? month
        currencyCode = budget?.spendingLimit.currencyCode ?? Money.defaultCurrencyCode

        let available = Category.expenseCategories.filter { $0.id == budget?.categoryID || !budgetedCategoryIDs.contains($0.id) }
        state.categories = available
        state.selectedCategoryID = budget?.categoryID ?? available.first?.id
        state.limitText = budget.map { MoneyFormatter().editingString(from: $0.spendingLimit) } ?? ""
        state.isEditingExisting = budget != nil
        state.title = budget == nil ? String(localized: "New budget") : String(localized: "Edit budget")
        state.currencySymbol = MoneyFormatter().currencySymbol(for: currencyCode)
        let monthTitle = TransactionDateFormatter.monthTitle(for: self.month, calendar: calendar)
        state.footnote = String(localized: "Repeats every month starting in \(monthTitle).")
        updateSaveEnabled()
    }

    func selectCategory(id: UUID) {
        state.selectedCategoryID = id
        updateSaveEnabled()
    }

    func setLimitText(_ text: String) {
        state.limitText = text
        updateSaveEnabled()
    }

    func save() async throws {
        guard let categoryID = state.selectedCategoryID, let limit = parsedLimit, limit.isPositive else { return }
        let budget = Budget(id: existing?.id ?? UUID(), categoryID: categoryID, month: month, spendingLimit: limit)
        try await budgetRepository.save(budget)
    }

    func delete() async throws {
        guard let existing else { return }
        try await budgetRepository.delete(id: existing.id)
    }

    private var parsedLimit: Money? {
        Money(parsing: state.limitText, currencyCode: currencyCode)
    }

    private func updateSaveEnabled() {
        state.isSaveEnabled = state.selectedCategoryID != nil && (parsedLimit?.isPositive ?? false)
    }
}
