import Foundation

/// An account choice shown in pickers, with its current balance.
struct AccountOption: Hashable, Identifiable {
    let id: UUID
    let name: String
    let kind: Account.Kind
    let balanceText: String
}

extension AccountOption {
    static func options(accounts: [Account], transactions: [Transaction], formatter: MoneyFormatter) -> [AccountOption] {
        let calculator = BalanceCalculator()
        return accounts.map {
            AccountOption(
                id: $0.id,
                name: $0.name,
                kind: $0.kind,
                balanceText: formatter.string(from: calculator.balance(of: $0, transactions: transactions))
            )
        }
    }
}
