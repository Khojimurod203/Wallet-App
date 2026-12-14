import UIKit

/// A category symbol on a softly tinted rounded square.
final class CategoryIconView: UIView {
    private let imageView = UIImageView()

    init(size: CGFloat = 38) {
        super.init(frame: .zero)
        layer.cornerRadius = size / 4
        layer.cornerCurve = .continuous
        imageView.contentMode = .scaleAspectFit
        imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: size * 0.42, weight: .semibold)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(imageView)
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: size),
            heightAnchor.constraint(equalToConstant: size),
            imageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        isAccessibilityElement = false
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(with category: Category) {
        configure(symbolName: category.symbolName, tint: WalletDesign.tint(for: category))
    }

    func configure(symbolName: String, tint: UIColor) {
        imageView.image = UIImage(systemName: symbolName)
        imageView.tintColor = tint
        backgroundColor = tint.withAlphaComponent(0.14)
    }
}
