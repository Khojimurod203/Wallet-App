import UIKit

/// Date, greeting and the total balance across all accounts.
final class BalanceHeaderView: UIView {
    private let dateLabel = WalletDesign.label(size: 12, color: WalletDesign.muted)
    private let greetingLabel = WalletDesign.label(size: 22, weight: .bold)
    private let balanceTitleLabel = WalletDesign.label(String(localized: "Total balance"), size: 13, color: WalletDesign.muted)
    private let balanceLabel = WalletDesign.moneyLabel(size: 32)

    override init(frame: CGRect) {
        super.init(frame: frame)
        greetingLabel.accessibilityTraits = .header
        let greeting = WalletDesign.stack([dateLabel, greetingLabel], spacing: 1)
        let balance = WalletDesign.stack([balanceTitleLabel, balanceLabel], spacing: 2)
        let stack = WalletDesign.stack([greeting, balance], spacing: 16)
        WalletDesign.embed(stack, in: self, inset: 0)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(date: String, greeting: String, balance: String) {
        dateLabel.text = date
        greetingLabel.text = greeting
        balanceLabel.text = balance
        balanceLabel.accessibilityLabel = String(localized: "Total balance \(balance)")
        balanceTitleLabel.isAccessibilityElement = false
    }
}
