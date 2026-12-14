import Foundation

protocol TransactionRepository {
    func fetchTransactions() async throws -> [Transaction]
    func save(_ transaction: Transaction) async throws
    func delete(id: UUID) async throws
}
