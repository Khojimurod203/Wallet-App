import CoreData

final class CoreDataBudgetRepository: BudgetRepository {
    private let context: NSManagedObjectContext

    init(stack: CoreDataStack = .shared) {
        context = stack.viewContext
    }

    func fetchBudgets() async throws -> [Budget] {
        let request = NSFetchRequest<BudgetEntity>(entityName: "BudgetEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "month", ascending: true)]
        return try context.fetch(request).compactMap(BudgetMapper.budget(from:))
    }

    func save(_ budget: Budget) async throws {
        let entity = try context.existingObject(BudgetEntity.self, id: budget.id) ?? BudgetEntity(context: context)
        BudgetMapper.apply(budget, to: entity)
        try context.saveAndNotify()
    }

    func delete(id: UUID) async throws {
        guard let entity = try context.existingObject(BudgetEntity.self, id: id) else { return }
        context.delete(entity)
        try context.saveAndNotify()
    }
}
