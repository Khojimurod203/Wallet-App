import Foundation

enum BudgetMapper {
    static func budget(from entity: BudgetEntity) -> Budget? {
        guard let id = entity.id,
              let categoryID = entity.categoryID,
              let month = entity.month,
              let currencyCode = entity.currencyCode
        else { return nil }
        return Budget(
            id: id,
            categoryID: categoryID,
            month: month,
            spendingLimit: Money(minorUnits: entity.limitMinor, currencyCode: currencyCode)
        )
    }

    static func apply(_ budget: Budget, to entity: BudgetEntity) {
        entity.id = budget.id
        entity.categoryID = budget.categoryID
        entity.month = budget.month
        entity.limitMinor = budget.spendingLimit.minorUnits
        entity.currencyCode = budget.spendingLimit.currencyCode
    }
}
