import UIKit

/// A colored card showing one account's balance. Tapping it lets the user correct the balance.
final class AccountCardView: UIControl {
    private let iconView = UIImageView()
    private let nameLabel = WalletDesign.label(size: 14, weight: .semibold, color: .white)
    private let balanceLabel = WalletDesign.moneyLabel(size: 18, color: .white)
    private let detailLabel = WalletDesign.label(size: 11, weight: .semibold, color: UIColor(white: 1, alpha: 0.85))

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.cornerRadius = 17
        layer.cornerCurve = .continuous
        iconView.tintColor = .white
        iconView.setContentHuggingPriority(.required, for: .horizontal)
        balanceLabel.adjustsFontSizeToFitWidth = true
        balanceLabel.minimumScaleFactor = 0.7
        balanceLabel.numberOfLines = 1

        let title = WalletDesign.stack([iconView, nameLabel], axis: .horizontal, spacing: 6)
        title.alignment = .center
        let stack = WalletDesign.stack([title, balanceLabel, detailLabel], spacing: 8)
        stack.isUserInteractionEnabled = false
        WalletDesign.embed(stack, in: self, inset: 14)
        heightAnchor.constraint(greaterThanOrEqualToConstant: 110).isActive = true

        isAccessibilityElement = true
        accessibilityTraits = .button
        accessibilityHint = String(localized: "Sets the current balance")
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override var isHighlighted: Bool {
        didSet { alpha = isHighlighted ? 0.8 : 1 }
    }

    func configure(with model: HomeViewState.AccountCard) {
        backgroundColor = WalletDesign.accountColor(for: model.kind)
        iconView.image = UIImage(systemName: WalletDesign.accountSymbol(for: model.kind))
        nameLabel.text = model.name
        balanceLabel.text = model.balanceText
        detailLabel.text = model.detailText
        accessibilityLabel = "\(model.name), \(model.balanceText)"
        accessibilityValue = model.detailText
    }
}
