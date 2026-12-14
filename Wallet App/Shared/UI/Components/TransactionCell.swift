import UIKit

final class TransactionCell: UICollectionViewListCell {
    private let rowView = TransactionRowView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        rowView.isAccessibilityElement = false
        contentView.addSubview(rowView)
        rowView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            rowView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            rowView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            rowView.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            rowView.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(with model: TransactionRowModel) {
        rowView.configure(with: model)
        accessibilityLabel = rowView.accessibilityLabel
        accessibilityValue = rowView.accessibilityValue
        var background = UIBackgroundConfiguration.listCell()
        background.backgroundColor = WalletDesign.surface
        backgroundConfiguration = background
    }
}
