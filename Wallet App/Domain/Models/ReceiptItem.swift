import Foundation

nonisolated struct ReceiptItem: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var name: String
    var amount: Money
    /// 0…1 — how sure the parser is that this line was read correctly.
    var confidence: Double
}
