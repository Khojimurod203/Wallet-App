import Foundation

protocol AccountRepository {
    func fetchAccounts() async throws -> [Account]
    func save(_ account: Account) async throws
    func delete(id: UUID) async throws
}
