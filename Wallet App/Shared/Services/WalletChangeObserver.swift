import Foundation

/// Calls `reload` every time a repository saves or deletes data, for as long as `owner` is alive.
/// View models use this so every screen refreshes after changes made elsewhere (e.g. in a modal editor).
@discardableResult
func observeWalletChanges<Owner: AnyObject>(_ owner: Owner, reload: @escaping (Owner) async -> Void) -> Task<Void, Never> {
    Task { [weak owner] in
        for await _ in NotificationCenter.default.notifications(named: .walletDataDidChange) {
            guard let owner else { return }
            await reload(owner)
        }
    }
}
