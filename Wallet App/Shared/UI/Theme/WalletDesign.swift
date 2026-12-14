import UIKit

enum WalletDesign {
    // MARK: Colors (light / dark)

    static let canvas = dynamic(light: UIColor(red: 0.95, green: 0.96, blue: 0.95, alpha: 1), dark: UIColor(red: 0.05, green: 0.06, blue: 0.06, alpha: 1))
    static let surface = dynamic(light: .white, dark: UIColor(red: 0.11, green: 0.13, blue: 0.12, alpha: 1))
    static let ink = dynamic(light: UIColor(red: 0.05, green: 0.08, blue: 0.07, alpha: 1), dark: UIColor(red: 0.93, green: 0.95, blue: 0.94, alpha: 1))
    /// Text drawn on top of an `ink` background.
    static let inkContrast = dynamic(light: .white, dark: UIColor(red: 0.05, green: 0.08, blue: 0.07, alpha: 1))
    static let muted = dynamic(light: UIColor(red: 0.38, green: 0.42, blue: 0.40, alpha: 1), dark: UIColor(red: 0.62, green: 0.66, blue: 0.64, alpha: 1))
    static let green = dynamic(light: UIColor(red: 0.03, green: 0.43, blue: 0.31, alpha: 1), dark: UIColor(red: 0.25, green: 0.80, blue: 0.58, alpha: 1))
    static let orange = dynamic(light: UIColor(red: 0.75, green: 0.25, blue: 0.07, alpha: 1), dark: UIColor(red: 1.0, green: 0.56, blue: 0.36, alpha: 1))
    static let separator = dynamic(light: .systemGray5, dark: UIColor(white: 1, alpha: 0.12))
    /// Always-dark surface for hero cards and the scanner, in both appearances.
    static let night = UIColor(red: 0.05, green: 0.08, blue: 0.07, alpha: 1)
    static let nightSecondaryText = UIColor(white: 0.76, alpha: 1)
    static let brightGreen = UIColor(red: 0, green: 0.84, blue: 0.61, alpha: 1)
    /// Fixed backgrounds for account cards; white text stays readable in both appearances.
    static let cardAccount = UIColor(red: 0.03, green: 0.43, blue: 0.31, alpha: 1)
    static let cashAccount = UIColor(red: 0.80, green: 0.33, blue: 0.10, alpha: 1)

    static func accountColor(for kind: Account.Kind) -> UIColor {
        kind == .card ? cardAccount : cashAccount
    }

    static func accountSymbol(for kind: Account.Kind) -> String {
        kind == .card ? "creditcard" : "banknote"
    }

    static func tint(for category: Category) -> UIColor {
        let palette: [UIColor] = [.systemGreen, .systemBlue, .systemOrange, .systemPurple, .systemTeal, .systemRed, .systemPink, .systemGray]
        if category.type == .income { return .systemBlue }
        let index = Category.expenseCategories.firstIndex(of: category) ?? palette.count - 1
        return palette[index % palette.count]
    }

    private static func dynamic(light: UIColor, dark: UIColor) -> UIColor {
        UIColor { $0.userInterfaceStyle == .dark ? dark : light }
    }

    // MARK: Fonts

    /// A system font that grows with the user's Dynamic Type setting.
    static func font(size: CGFloat, weight: UIFont.Weight = .regular, monospacedDigits: Bool = false) -> UIFont {
        let base: UIFont = monospacedDigits
            ? .monospacedDigitSystemFont(ofSize: size, weight: weight)
            : .systemFont(ofSize: size, weight: weight)
        return UIFontMetrics.default.scaledFont(for: base)
    }

    // MARK: Builders

    static func label(_ text: String = "", size: CGFloat, weight: UIFont.Weight = .regular, color: UIColor = ink) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = color
        label.font = font(size: size, weight: weight)
        label.numberOfLines = 0
        label.adjustsFontForContentSizeCategory = true
        return label
    }

    static func moneyLabel(_ text: String = "", size: CGFloat = 17, color: UIColor = ink) -> UILabel {
        let label = label(text, size: size, weight: .bold, color: color)
        label.font = font(size: size, weight: .bold, monospacedDigits: true)
        return label
    }

    static func card() -> UIView {
        let view = UIView()
        view.backgroundColor = surface
        view.layer.cornerRadius = 17
        view.layer.cornerCurve = .continuous
        return view
    }

    static func stack(_ arranged: [UIView] = [], axis: NSLayoutConstraint.Axis = .vertical, spacing: CGFloat = 8) -> UIStackView {
        let stack = UIStackView(arrangedSubviews: arranged)
        stack.axis = axis
        stack.spacing = spacing
        stack.alignment = .fill
        return stack
    }

    static func button(_ title: String, color: UIColor = green) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.baseBackgroundColor = color
        configuration.baseForegroundColor = .white
        configuration.cornerStyle = .large
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 18, bottom: 14, trailing: 18)
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = font(size: 16, weight: .semibold)
            return attributes
        }
        return UIButton(configuration: configuration)
    }

    static func embed(_ content: UIView, in card: UIView, inset: CGFloat = 14) {
        content.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(content)
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: card.topAnchor, constant: inset),
            content.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: inset),
            content.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -inset),
            content.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -inset)
        ])
    }

    static func spacer() -> UIView {
        let view = UIView()
        view.setContentHuggingPriority(.defaultLow, for: .horizontal)
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return view
    }
}

extension UIViewController {
    @discardableResult
    func installScrollableContent(_ content: UIView, horizontalInset: CGFloat = 16) -> UIScrollView {
        view.backgroundColor = WalletDesign.canvas
        let scroll = UIScrollView()
        scroll.alwaysBounceVertical = true
        scroll.showsVerticalScrollIndicator = false
        scroll.keyboardDismissMode = .interactive
        scroll.translatesAutoresizingMaskIntoConstraints = false
        content.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        scroll.addSubview(content)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 12),
            content.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: horizontalInset),
            content.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -horizontalInset),
            content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -24)
        ])
        return scroll
    }

    /// Shows a simple alert for an error the user should know about.
    func presentError(_ message: String, title: String = String(localized: "Something went wrong")) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: String(localized: "OK"), style: .default))
        present(alert, animated: true)
    }
}
