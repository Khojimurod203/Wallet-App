import UIKit

/// One line item read from a receipt.
final class ReceiptItemRowView: UIView {
    private let warningIcon = UIImageView(image: UIImage(systemName: "exclamationmark.triangle.fill"))
    private let nameLabel = WalletDesign.label(size: 14)
    private let amountLabel = WalletDesign.moneyLabel(size: 14)

    override init(frame: CGRect) {
        super.init(frame: frame)
        warningIcon.tintColor = .systemYellow
        warningIcon.setContentHuggingPriority(.required, for: .horizontal)
        amountLabel.setContentHuggingPriority(.required, for: .horizontal)
        amountLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        let row = WalletDesign.stack([warningIcon, nameLabel, amountLabel], axis: .horizontal, spacing: 8)
        row.alignment = .firstBaseline
        WalletDesign.embed(row, in: self, inset: 0)
        isAccessibilityElement = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(with item: ReceiptReviewViewState.ItemRow) {
        nameLabel.text = item.name
        amountLabel.text = item.amountText
        amountLabel.textColor = item.isDiscount ? WalletDesign.green : WalletDesign.ink
        warningIcon.isHidden = !item.isUncertain
        accessibilityLabel = "\(item.name), \(item.amountText)"
        accessibilityValue = item.isUncertain ? String(localized: "May be misread") : nil
    }
}
