import UIKit

/// The large amount being typed and a summary line underneath.
final class AmountInputView: UIView {
    private let amountLabel = WalletDesign.moneyLabel(size: 36)
    private let detailLabel = WalletDesign.label(size: 14, weight: .semibold, color: WalletDesign.muted)

    override init(frame: CGRect) {
        super.init(frame: frame)
        amountLabel.textAlignment = .center
        amountLabel.numberOfLines = 1
        amountLabel.adjustsFontSizeToFitWidth = true
        amountLabel.minimumScaleFactor = 0.5
        amountLabel.accessibilityTraits = .updatesFrequently
        detailLabel.textAlignment = .center
        WalletDesign.embed(WalletDesign.stack([amountLabel, detailLabel], spacing: 4), in: self, inset: 4)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(amount: String, detail: String, type: TransactionType, isZero: Bool) {
        amountLabel.text = amount
        amountLabel.textColor = isZero ? WalletDesign.muted : (type == .income ? WalletDesign.green : WalletDesign.ink)
        amountLabel.accessibilityLabel = String(localized: "Amount \(amount)")
        detailLabel.text = detail
    }
}
