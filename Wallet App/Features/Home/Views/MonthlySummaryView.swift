import UIKit

/// This month's income, spending, net result and how spending splits across accounts.
final class MonthlySummaryView: UIView {
    private let monthLabel = WalletDesign.label(size: 17, weight: .bold)
    private let netLabel = WalletDesign.label(size: 12, weight: .bold)
    private let incomeValue = WalletDesign.moneyLabel(size: 16, color: WalletDesign.green)
    private let expenseValue = WalletDesign.moneyLabel(size: 16, color: WalletDesign.orange)
    private let splitSection = WalletDesign.stack(spacing: 8)
    private let bar = WalletDesign.stack(axis: .horizontal, spacing: 3)
    private let legend = WalletDesign.stack(axis: .horizontal, spacing: 12)

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = WalletDesign.surface
        layer.cornerRadius = 17
        layer.cornerCurve = .continuous

        monthLabel.accessibilityTraits = .header
        netLabel.setContentHuggingPriority(.required, for: .horizontal)
        let header = WalletDesign.stack([monthLabel, WalletDesign.spacer(), netLabel], axis: .horizontal)
        header.alignment = .firstBaseline

        let metrics = WalletDesign.stack([
            metric(String(localized: "↑  Money in"), incomeValue),
            metric(String(localized: "↓  Money out"), expenseValue)
        ], axis: .horizontal, spacing: 18)
        metrics.distribution = .fillEqually

        let divider = UIView()
        divider.backgroundColor = WalletDesign.separator
        divider.heightAnchor.constraint(equalToConstant: 1).isActive = true

        bar.heightAnchor.constraint(equalToConstant: 6).isActive = true
        bar.layer.cornerRadius = 3
        bar.clipsToBounds = true
        splitSection.addArrangedSubview(WalletDesign.label(String(localized: "Money out, by how you paid"), size: 11, color: WalletDesign.muted))
        splitSection.addArrangedSubview(bar)
        splitSection.addArrangedSubview(legend)

        let stack = WalletDesign.stack([header, metrics, divider, splitSection], spacing: 12)
        WalletDesign.embed(stack, in: self)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(with summary: HomeViewState.MonthSummary) {
        monthLabel.text = summary.monthTitle
        netLabel.text = summary.netText
        netLabel.textColor = summary.isNetNegative ? WalletDesign.orange : WalletDesign.green
        incomeValue.text = summary.incomeText
        expenseValue.text = summary.expenseText

        splitSection.isHidden = summary.paymentShares.isEmpty
        bar.arrangedSubviews.forEach { $0.removeFromSuperview() }
        legend.arrangedSubviews.forEach { $0.removeFromSuperview() }
        var previousSegment: UIView?
        var previousFraction = 1.0
        for share in summary.paymentShares {
            let color = WalletDesign.accountColor(for: share.kind)
            let segment = UIView()
            segment.backgroundColor = color
            bar.addArrangedSubview(segment)
            // Segment widths are proportional to each account's share of spending.
            if let previousSegment, share.fraction > 0 {
                previousSegment.widthAnchor.constraint(equalTo: segment.widthAnchor, multiplier: previousFraction / share.fraction).isActive = true
            }
            previousSegment = segment
            previousFraction = share.fraction
            legend.addArrangedSubview(WalletDesign.label("● \(share.name)  \(share.amountText)", size: 11, weight: .semibold, color: color))
        }
        legend.addArrangedSubview(WalletDesign.spacer())
    }

    private func metric(_ title: String, _ value: UILabel) -> UIView {
        WalletDesign.stack([WalletDesign.label(title, size: 12, color: WalletDesign.muted), value], spacing: 4)
    }
}
