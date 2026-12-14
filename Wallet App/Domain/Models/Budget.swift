import Foundation

/// A monthly spending limit for one category. It recurs every month starting from `month`.
nonisolated struct Budget: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var categoryID: UUID
    var month: Date
    var spendingLimit: Money
}
