import UIKit

/// Icon, title, subtitle and signed amount for a transaction.
final class TransactionRowView: UIView {
    /// When set, tapping the row calls this closure.
    var onTap: (() -> Void)? {
        didSet {
            tapRecognizer.isEnabled = onTap != nil
            accessibilityTraits = onTap != nil ? .button : .none
        }
    }

    private lazy var tapRecognizer = UITapGestureRecognizer(target: self, action: #selector(didTap))
    private let icon = CategoryIconView()
    private let titleLabel = WalletDesign.label(size: 15, weight: .semibold)
    private let subtitleLabel = WalletDesign.label(size: 11, color: WalletDesign.muted)
    private let amountLabel = WalletDesign.moneyLabel(size: 14)

    override init(frame: CGRect) {
        super.init(frame: frame)
        amountLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        amountLabel.setContentHuggingPriority(.required, for: .horizontal)
        amountLabel.textAlignment = .right

        let copy = WalletDesign.stack([titleLabel, subtitleLabel], spacing: 2)
        let row = WalletDesign.stack([icon, copy, amountLabel], axis: .horizontal, spacing: 10)
        row.alignment = .center
        WalletDesign.embed(row, in: self, inset: 0)

        isAccessibilityElement = true
        tapRecognizer.isEnabled = false
        addGestureRecognizer(tapRecognizer)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func accessibilityActivate() -> Bool {
        guard let onTap else { return false }
        onTap()
        return true
    }

    @objc private func didTap() {
        onTap?()
    }

    func configure(with model: TransactionRowModel) {
        icon.configure(with: model.category)
        titleLabel.text = model.title
        subtitleLabel.text = model.subtitle
        amountLabel.text = model.amountText
        amountLabel.textColor = model.isIncome ? WalletDesign.green : WalletDesign.orange
        accessibilityLabel = "\(model.title), \(model.amountText)"
        accessibilityValue = model.subtitle
    }
}
