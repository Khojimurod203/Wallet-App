import Foundation

extension Notification.Name {
    /// Posted after any repository saves or deletes data, so screens can reload.
    nonisolated static let walletDataDidChange = Notification.Name("WalletDataDidChange")
}
