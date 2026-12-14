import Foundation

extension UUID {
    /// Deterministic identifiers for built-in records (default accounts and categories),
    /// so stored references stay valid across launches.
    nonisolated static func stable(group: UInt8, index: UInt8) -> UUID {
        UUID(uuid: (0x57, 0x41, 0x4C, 0x4C, 0x45, 0x54, 0x00, group, 0, 0, 0, 0, 0, 0, 0, index))
    }
}
