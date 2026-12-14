import Foundation

nonisolated struct Account: Identifiable, Codable, Hashable, Sendable {
    enum Kind: String, Codable, Sendable { case card, cash }
    let id: UUID
    var name: String
    var kind: Kind
    var openingBalance: Money
}

extension Account {
    /// Every wallet starts with one card and one cash account.
    nonisolated static let defaultCard = Account(id: .stable(group: 3, index: 1), name: String(localized: "Card"), kind: .card, openingBalance: .zero())
    nonisolated static let defaultCash = Account(id: .stable(group: 3, index: 2), name: String(localized: "Cash"), kind: .cash, openingBalance: .zero())
    nonisolated static let defaults = [defaultCard, defaultCash]
}
