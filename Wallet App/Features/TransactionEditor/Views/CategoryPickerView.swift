import UIKit

/// A grid of category buttons, four per row, with one selected.
final class CategoryPickerView: UIView {
    var onSelect: ((UUID) -> Void)?

    private let grid = WalletDesign.stack(spacing: 8)
    private var buttons: [UUID: UIButton] = [:]
    private var categories: [Category] = []
    private var selectedID: UUID?

    override init(frame: CGRect) {
        super.init(frame: frame)
        WalletDesign.embed(grid, in: self, inset: 0)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(categories: [Category], selectedID: UUID?) {
        if categories != self.categories {
            self.categories = categories
            rebuild()
        }
        self.selectedID = selectedID
        updateSelection()
    }

    private func rebuild() {
        grid.arrangedSubviews.forEach { $0.removeFromSuperview() }
        buttons = [:]
        let columns = 4
        for start in stride(from: 0, to: categories.count, by: columns) {
            let row = WalletDesign.stack(axis: .horizontal, spacing: 7)
            row.distribution = .fillEqually
            for category in categories[start..<min(start + columns, categories.count)] {
                let button = makeButton(for: category)
                buttons[category.id] = button
                row.addArrangedSubview(button)
            }
            // Keep button widths equal in a partly filled last row.
            for _ in 0..<(columns - row.arrangedSubviews.count) { row.addArrangedSubview(UIView()) }
            grid.addArrangedSubview(row)
        }
    }

    private func makeButton(for category: Category) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.image = UIImage(systemName: category.symbolName)
        configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 15, weight: .semibold)
        configuration.imagePlacement = .top
        configuration.imagePadding = 4
        configuration.title = category.name
        configuration.background.cornerRadius = 12
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 2, bottom: 8, trailing: 2)
        configuration.titleLineBreakMode = .byTruncatingTail
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = WalletDesign.font(size: 11, weight: .semibold)
            return attributes
        }
        let button = UIButton(configuration: configuration, primaryAction: UIAction { [weak self] _ in
            self?.onSelect?(category.id)
        })
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 56).isActive = true
        return button
    }

    private func updateSelection() {
        for category in categories {
            guard let button = buttons[category.id] else { continue }
            let isSelected = category.id == selectedID
            button.configuration?.baseBackgroundColor = isSelected ? WalletDesign.green : WalletDesign.surface
            button.configuration?.baseForegroundColor = isSelected ? .white : WalletDesign.ink
            button.accessibilityTraits = isSelected ? [.button, .selected] : .button
        }
    }
}
