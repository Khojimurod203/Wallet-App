import UIKit

/// A pill-style segmented control. Sends `.valueChanged` when the user picks a segment.
final class SegmentedFilterView: UIControl {
    private let stack = WalletDesign.stack(axis: .horizontal, spacing: 4)
    private var buttons: [UIButton] = []
    private(set) var selectedIndex = 0

    var titles: [String] = [] {
        didSet {
            guard titles != oldValue else { return }
            rebuildButtons()
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = WalletDesign.surface
        layer.cornerRadius = 14
        layer.cornerCurve = .continuous
        stack.distribution = .fillEqually
        WalletDesign.embed(stack, in: self, inset: 4)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func setSelectedIndex(_ index: Int) {
        guard buttons.indices.contains(index) else { return }
        selectedIndex = index
        updateAppearance()
    }

    private func rebuildButtons() {
        buttons.forEach { $0.removeFromSuperview() }
        buttons = titles.enumerated().map { index, title in
            var configuration = UIButton.Configuration.plain()
            configuration.title = title
            configuration.background.cornerRadius = 10
            configuration.contentInsets = NSDirectionalEdgeInsets(top: 9, leading: 6, bottom: 9, trailing: 6)
            configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
                var attributes = attributes
                attributes.font = WalletDesign.font(size: 13, weight: .semibold)
                return attributes
            }
            let button = UIButton(configuration: configuration, primaryAction: UIAction { [weak self] _ in
                guard let self, self.selectedIndex != index else { return }
                self.setSelectedIndex(index)
                self.sendActions(for: .valueChanged)
            })
            button.titleLabel?.adjustsFontForContentSizeCategory = true
            stack.addArrangedSubview(button)
            return button
        }
        selectedIndex = min(selectedIndex, max(titles.count - 1, 0))
        updateAppearance()
    }

    private func updateAppearance() {
        for (index, button) in buttons.enumerated() {
            let isSelected = index == selectedIndex
            button.configuration?.baseForegroundColor = isSelected ? WalletDesign.inkContrast : WalletDesign.muted
            button.configuration?.background.backgroundColor = isSelected ? WalletDesign.ink : .clear
            button.accessibilityTraits = isSelected ? [.button, .selected] : .button
        }
    }
}
