import UIKit

/// Side-by-side account cards with balances; the selected one gets a green border.
final class AccountPickerView: UIView {
    var onSelect: ((UUID) -> Void)?

    private let row = WalletDesign.stack(axis: .horizontal, spacing: 9)
    private var cards: [UUID: AccountChoiceCard] = [:]
    private var options: [AccountOption] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        row.distribution = .fillEqually
        WalletDesign.embed(row, in: self, inset: 0)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(options: [AccountOption], selectedID: UUID?) {
        if options != self.options {
            self.options = options
            row.arrangedSubviews.forEach { $0.removeFromSuperview() }
            cards = [:]
            for option in options {
                let card = AccountChoiceCard(option: option)
                card.addAction(UIAction { [weak self] _ in self?.onSelect?(option.id) }, for: .primaryActionTriggered)
                cards[option.id] = card
                row.addArrangedSubview(card)
            }
        }
        for (id, card) in cards {
            card.isSelected = id == selectedID
        }
    }
}

private final class AccountChoiceCard: UIControl {
    init(option: AccountOption) {
        super.init(frame: .zero)
        backgroundColor = WalletDesign.surface
        layer.cornerRadius = 17
        layer.cornerCurve = .continuous

        let icon = UIImageView(image: UIImage(systemName: WalletDesign.accountSymbol(for: option.kind)))
        icon.tintColor = WalletDesign.accountColor(for: option.kind)
        let name = WalletDesign.label(option.name, size: 14, weight: .semibold)
        let title = WalletDesign.stack([icon, name], axis: .horizontal, spacing: 6)
        title.alignment = .center
        let balance = WalletDesign.moneyLabel(option.balanceText, size: 15)
        balance.adjustsFontSizeToFitWidth = true
        balance.minimumScaleFactor = 0.7
        let stack = WalletDesign.stack([title, balance], spacing: 6)
        stack.isUserInteractionEnabled = false
        WalletDesign.embed(stack, in: self)

        isAccessibilityElement = true
        accessibilityLabel = "\(option.name), \(option.balanceText)"
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override var isSelected: Bool {
        didSet {
            layer.borderWidth = isSelected ? 2 : 0
            accessibilityTraits = isSelected ? [.button, .selected] : .button
        }
    }

    override var isHighlighted: Bool {
        didSet { alpha = isHighlighted ? 0.7 : 1 }
    }

    override func updateProperties() {
        super.updateProperties()
        // CGColor doesn't adapt to dark mode by itself; this re-runs when the trait collection changes.
        layer.borderColor = WalletDesign.green.resolvedColor(with: traitCollection).cgColor
    }
}
