import UIKit

/// The type filter (All / Spent / Earned) and the account filter.
final class HistoryFilterView: UIView {
    let typeFilter = SegmentedFilterView()
    let accountFilter = SegmentedFilterView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        typeFilter.accessibilityLabel = String(localized: "Transaction type")
        accountFilter.accessibilityLabel = String(localized: "Account")
        WalletDesign.embed(WalletDesign.stack([typeFilter, accountFilter], spacing: 8), in: self, inset: 0)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }
}
