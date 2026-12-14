import UIKit

/// A 3×4 number pad with the locale's decimal separator and a delete key.
final class NumericKeypadView: UIView {
    var onKey: ((NumericKey) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        let separator = Locale.current.decimalSeparator ?? ","
        let layout: [[(String, NumericKey)]] = [
            [("1", .digit(1)), ("2", .digit(2)), ("3", .digit(3))],
            [("4", .digit(4)), ("5", .digit(5)), ("6", .digit(6))],
            [("7", .digit(7)), ("8", .digit(8)), ("9", .digit(9))],
            [(separator, .decimalSeparator), ("0", .digit(0)), ("⌫", .delete)]
        ]
        let grid = WalletDesign.stack(spacing: 6)
        for row in layout {
            let rowStack = WalletDesign.stack(axis: .horizontal, spacing: 6)
            rowStack.distribution = .fillEqually
            row.forEach { rowStack.addArrangedSubview(makeKey(title: $0.0, key: $0.1)) }
            grid.addArrangedSubview(rowStack)
        }
        WalletDesign.embed(grid, in: self, inset: 0)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    private func makeKey(title: String, key: NumericKey) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.baseBackgroundColor = WalletDesign.surface
        configuration.baseForegroundColor = WalletDesign.ink
        configuration.background.cornerRadius = 12
        if key == .delete {
            configuration.image = UIImage(systemName: "delete.left")
        } else {
            configuration.title = title
            configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
                var attributes = attributes
                attributes.font = WalletDesign.font(size: 22, weight: .medium)
                return attributes
            }
        }
        let button = UIButton(configuration: configuration, primaryAction: UIAction { [weak self] _ in
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            self?.onKey?(key)
        })
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 50).isActive = true
        switch key {
        case .delete: button.accessibilityLabel = String(localized: "Delete")
        case .decimalSeparator: button.accessibilityLabel = String(localized: "Decimal separator")
        case .digit: break
        }
        return button
    }
}
