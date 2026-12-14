import UIKit

/// One budget: category, spent / limit, a progress bar and an optional warning. Tap to edit.
final class BudgetCategoryCardView: UIControl {
    private static let overBudgetColor = UIColor(red: 0.98, green: 0.33, blue: 0.10, alpha: 1)

    private let icon = CategoryIconView(size: 32)
    private let titleLabel = WalletDesign.label(size: 17, weight: .bold)
    private let amountLabel = WalletDesign.moneyLabel(size: 16)
    private let progressView = UIProgressView(progressViewStyle: .default)
    private let detailLabel = WalletDesign.label(size: 13, weight: .semibold)

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = WalletDesign.surface
        layer.cornerRadius = 18
        layer.cornerCurve = .continuous

        amountLabel.setContentHuggingPriority(.required, for: .horizontal)
        amountLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        let heading = WalletDesign.stack([icon, titleLabel, amountLabel], axis: .horizontal, spacing: 10)
        heading.alignment = .center

        progressView.trackTintColor = WalletDesign.separator
        progressView.layer.cornerRadius = 4
        progressView.clipsToBounds = true
        progressView.heightAnchor.constraint(equalToConstant: 8).isActive = true

        let body = WalletDesign.stack([heading, progressView, detailLabel], spacing: 11)
        body.isUserInteractionEnabled = false
        WalletDesign.embed(body, in: self, inset: 16)

        isAccessibilityElement = true
        accessibilityTraits = .button
        accessibilityHint = String(localized: "Edits the budget")
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override var isHighlighted: Bool {
        didSet { alpha = isHighlighted ? 0.7 : 1 }
    }

    func configure(with row: BudgetsViewState.Row) {
        icon.configure(with: row.category)
        titleLabel.text = row.category.name
        amountLabel.text = row.amountText
        amountLabel.textColor = row.isOverBudget ? WalletDesign.orange : WalletDesign.muted
        progressView.progress = Float(row.progress)
        progressView.progressTintColor = row.isOverBudget ? Self.overBudgetColor : WalletDesign.green
        detailLabel.text = row.detailText
        detailLabel.isHidden = row.detailText == nil
        detailLabel.textColor = row.isOverBudget ? WalletDesign.orange : WalletDesign.muted
        accessibilityLabel = row.category.name
        accessibilityValue = [row.amountText, row.detailText].compactMap { $0 }.joined(separator: ", ")
    }
}
