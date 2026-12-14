import CoreData
import OSLog

final class CoreDataStack {
    static let shared = CoreDataStack()

    /// Loaded once and shared, so several stacks (e.g. in-memory ones in tests) don't
    /// register competing entity descriptions for the same generated classes.
    private static let model: NSManagedObjectModel = {
        guard let url = Bundle(for: CoreDataStack.self).url(forResource: "Wallet", withExtension: "momd"),
              let model = NSManagedObjectModel(contentsOf: url)
        else { fatalError("Wallet.momd is missing from the app bundle") }
        return model
    }()

    let persistentContainer: NSPersistentContainer
    var viewContext: NSManagedObjectContext { persistentContainer.viewContext }

    init(inMemory: Bool = false) {
        persistentContainer = NSPersistentContainer(name: "Wallet", managedObjectModel: Self.model)
        if inMemory, let description = persistentContainer.persistentStoreDescriptions.first {
            description.url = URL(fileURLWithPath: "/dev/null")
        }
        persistentContainer.loadPersistentStores { _, error in
            if let error {
                // Without a store the app cannot show or keep any data, so stop here.
                Logger(subsystem: "WalletApp", category: "CoreData").fault("Failed to load store: \(error)")
                fatalError("Core Data failed to load: \(error)")
            }
        }
        viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        viewContext.automaticallyMergesChangesFromParent = true
    }
}

extension NSManagedObjectContext {
    /// Finds the object of an entity whose `id` attribute matches.
    func existingObject<T: NSManagedObject>(_ type: T.Type, id: UUID) throws -> T? {
        let request = NSFetchRequest<T>(entityName: String(describing: type))
        request.predicate = NSPredicate(format: "id == %@", id as NSUUID)
        request.fetchLimit = 1
        return try fetch(request).first
    }

    /// Saves pending changes and tells the app that wallet data changed.
    func saveAndNotify() throws {
        guard hasChanges else { return }
        try save()
        NotificationCenter.default.post(name: .walletDataDidChange, object: nil)
    }
}
