import UIKit

/// Centered symbol, title and message shown when a screen has no content.
final class EmptyStateView: UIView {
    private let imageView = UIImageView()
    private let titleLabel = WalletDesign.label(size: 17, weight: .bold)
    private let messageLabel = WalletDesign.label(size: 14, color: WalletDesign.muted)

    init(symbolName: String = "tray", title: String = "", message: String = "") {
        super.init(frame: .zero)
        imageView.tintColor = WalletDesign.muted
        imageView.contentMode = .scaleAspectFit
        imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 34, weight: .regular)
        titleLabel.textAlignment = .center
        messageLabel.textAlignment = .center

        let stack = WalletDesign.stack([imageView, titleLabel, messageLabel], spacing: 8)
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(greaterThanOrEqualTo: topAnchor, constant: 24),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -24),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24)
        ])
        configure(symbolName: symbolName, title: title, message: message)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(symbolName: String, title: String, message: String) {
        imageView.image = UIImage(systemName: symbolName)
        titleLabel.text = title
        messageLabel.text = message
        messageLabel.isHidden = message.isEmpty
    }
}
