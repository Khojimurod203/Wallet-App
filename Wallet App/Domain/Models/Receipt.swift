import Foundation

nonisolated struct Receipt: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var store: String
    var date: Date
    var total: Money
    var items: [ReceiptItem]
}
