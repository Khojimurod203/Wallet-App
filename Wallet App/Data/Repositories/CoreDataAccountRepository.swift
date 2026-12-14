import CoreData

final class CoreDataAccountRepository: AccountRepository {
    private let context: NSManagedObjectContext

    init(stack: CoreDataStack = .shared) {
        context = stack.viewContext
    }

    func fetchAccounts() async throws -> [Account] {
        var entities = try context.fetch(sortedRequest())
        if entities.isEmpty {
            // First launch: create the default card and cash accounts.
            for (index, account) in Account.defaults.enumerated() {
                let entity = AccountEntity(context: context)
                AccountMapper.apply(account, to: entity)
                entity.sortIndex = Int16(index)
            }
            try context.save()
            entities = try context.fetch(sortedRequest())
        }
        return entities.compactMap(AccountMapper.account(from:))
    }

    func save(_ account: Account) async throws {
        let entity: AccountEntity
        if let existing = try context.existingObject(AccountEntity.self, id: account.id) {
            entity = existing
        } else {
            entity = AccountEntity(context: context)
            entity.sortIndex = Int16(try context.count(for: sortedRequest()))
        }
        AccountMapper.apply(account, to: entity)
        try context.saveAndNotify()
    }

    func delete(id: UUID) async throws {
        guard let entity = try context.existingObject(AccountEntity.self, id: id) else { return }
        context.delete(entity)
        try context.saveAndNotify()
    }

    private func sortedRequest() -> NSFetchRequest<AccountEntity> {
        let request = NSFetchRequest<AccountEntity>(entityName: "AccountEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "sortIndex", ascending: true)]
        return request
    }
}
