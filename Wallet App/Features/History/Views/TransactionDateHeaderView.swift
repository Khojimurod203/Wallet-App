import UIKit

/// Section header in History: the day and that day's net total.
final class TransactionDateHeaderView: UICollectionReusableView {
    private let titleLabel = WalletDesign.label(size: 15, weight: .bold)
    private let totalLabel = WalletDesign.moneyLabel(size: 14)

    override init(frame: CGRect) {
        super.init(frame: frame)
        totalLabel.setContentHuggingPriority(.required, for: .horizontal)
        let row = WalletDesign.stack([titleLabel, WalletDesign.spacer(), totalLabel], axis: .horizontal)
        row.alignment = .firstBaseline
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            row.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6),
            row.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor)
        ])
        isAccessibilityElement = true
        accessibilityTraits = .header
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(with header: HistoryViewState.SectionHeader) {
        titleLabel.text = header.title
        totalLabel.text = header.totalText
        totalLabel.textColor = header.isTotalPositive ? WalletDesign.green : WalletDesign.ink
        accessibilityLabel = "\(header.title), \(header.totalText)"
    }
}
