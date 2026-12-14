import UIKit

/// Dark hero card: a progress ring with total spent against the total of all budgets.
final class BudgetSummaryView: UIView {
    private let ring = BudgetProgressRingView()
    private let limitLabel = WalletDesign.label(size: 14, color: WalletDesign.nightSecondaryText)
    private let spentLabel = WalletDesign.moneyLabel(size: 28, color: .white)
    private let remainingLabel = WalletDesign.label(size: 14, color: WalletDesign.nightSecondaryText)

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = WalletDesign.night
        layer.cornerRadius = 22
        layer.cornerCurve = .continuous

        spentLabel.adjustsFontSizeToFitWidth = true
        spentLabel.minimumScaleFactor = 0.6
        spentLabel.numberOfLines = 1
        let copy = WalletDesign.stack([limitLabel, spentLabel, remainingLabel], spacing: 8)
        let body = WalletDesign.stack([ring, copy], axis: .horizontal, spacing: 18)
        body.alignment = .center
        WalletDesign.embed(body, in: self, inset: 18)

        isAccessibilityElement = true
        accessibilityTraits = .summaryElement
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(with summary: BudgetsViewState.Summary) {
        ring.configure(progress: summary.progress, text: summary.percentText, isOverBudget: summary.isOverBudget)
        limitLabel.text = summary.limitText
        spentLabel.text = summary.spentText
        remainingLabel.text = summary.remainingText
        remainingLabel.textColor = summary.isOverBudget ? UIColor(red: 1, green: 0.55, blue: 0.4, alpha: 1) : WalletDesign.nightSecondaryText
        accessibilityLabel = "\(summary.percentText). \(summary.spentText). \(summary.limitText). \(summary.remainingText)"
    }
}

private final class BudgetProgressRingView: UIView {
    private let trackLayer = CAShapeLayer()
    private let progressLayer = CAShapeLayer()
    private let percentageLabel = WalletDesign.label(size: 22, weight: .bold, color: .white)

    init() {
        super.init(frame: .zero)
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = UIColor(red: 0.14, green: 0.20, blue: 0.18, alpha: 1).cgColor
        trackLayer.lineWidth = 11

        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.lineWidth = 11
        progressLayer.lineCap = .round
        progressLayer.strokeEnd = 0

        layer.addSublayer(trackLayer)
        layer.addSublayer(progressLayer)

        percentageLabel.textAlignment = .center
        percentageLabel.numberOfLines = 1
        percentageLabel.adjustsFontSizeToFitWidth = true
        percentageLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(percentageLabel)
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: 105),
            heightAnchor.constraint(equalToConstant: 105),
            percentageLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            percentageLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            percentageLabel.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor, constant: -28)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(progress: Double, text: String, isOverBudget: Bool) {
        progressLayer.strokeEnd = CGFloat(max(0, min(progress, 1)))
        progressLayer.strokeColor = (isOverBudget ? UIColor(red: 0.98, green: 0.33, blue: 0.10, alpha: 1) : WalletDesign.brightGreen).cgColor
        percentageLabel.text = text
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let inset = trackLayer.lineWidth / 2
        let path = UIBezierPath(ovalIn: bounds.insetBy(dx: inset, dy: inset)).cgPath
        trackLayer.path = path
        progressLayer.path = path
        trackLayer.frame = bounds
        progressLayer.frame = bounds
        // Start the ring at 12 o'clock.
        progressLayer.transform = CATransform3DMakeRotation(-.pi / 2, 0, 0, 1)
        progressLayer.position = CGPoint(x: bounds.midX, y: bounds.midY)
    }
}
