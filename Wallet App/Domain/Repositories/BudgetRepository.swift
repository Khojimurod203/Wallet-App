import Foundation

protocol BudgetRepository {
    func fetchBudgets() async throws -> [Budget]
    func save(_ budget: Budget) async throws
    func delete(id: UUID) async throws
}
