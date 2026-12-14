import CoreData

final class CoreDataTransactionRepository: TransactionRepository {
    private let context: NSManagedObjectContext

    init(stack: CoreDataStack = .shared) {
        context = stack.viewContext
    }

    func fetchTransactions() async throws -> [Transaction] {
        let request = NSFetchRequest<TransactionEntity>(entityName: "TransactionEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        return try context.fetch(request).compactMap(TransactionMapper.transaction(from:))
    }

    func save(_ transaction: Transaction) async throws {
        let entity = try context.existingObject(TransactionEntity.self, id: transaction.id) ?? TransactionEntity(context: context)
        do {
            try TransactionMapper.apply(transaction, to: entity)
            try context.saveAndNotify()
        } catch {
            context.rollback()
            throw error
        }
    }

    func delete(id: UUID) async throws {
        guard let entity = try context.existingObject(TransactionEntity.self, id: id) else { return }
        context.delete(entity)
        try context.saveAndNotify()
    }
}
