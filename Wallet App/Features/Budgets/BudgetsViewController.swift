import UIKit

final class BudgetsViewController: UIViewController {
    /// Asks the coordinator to open the editor: `nil` budget means a new one.
    var onEditBudget: ((_ budget: Budget?, _ month: Date, _ budgetedCategoryIDs: Set<UUID>) -> Void)?

    private let viewModel: BudgetsViewModel
    private let monthLabel = WalletDesign.label(size: 17, weight: .bold)
    private let summaryView = BudgetSummaryView()
    private let cardsStack = WalletDesign.stack(spacing: 12)
    private let emptyView = EmptyStateView(
        symbolName: "chart.pie",
        title: String(localized: "No budgets yet"),
        message: String(localized: "Set a monthly limit for a category to see how much you have left.")
    )
    private let errorLabel = WalletDesign.label(size: 13, weight: .semibold, color: WalletDesign.orange)
    private let addButton = DashedBorderButton(type: .system)
    private var renderedRows: [BudgetsViewState.Row] = []

    init(viewModel: BudgetsViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        buildInterface()
        Task { await viewModel.load() }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func updateProperties() {
        super.updateProperties()
        let state = viewModel.state
        monthLabel.text = state.monthTitle
        errorLabel.text = state.errorMessage
        errorLabel.isHidden = state.errorMessage == nil

        if let summary = state.summary {
            summaryView.configure(with: summary)
        }
        summaryView.isHidden = state.summary == nil
        emptyView.isHidden = !state.hasLoaded || !state.rows.isEmpty
        addButton.isHidden = !state.canAddBudget

        if state.rows != renderedRows {
            renderedRows = state.rows
            renderCards(state.rows)
        }
    }

    private func buildInterface() {
        let content = WalletDesign.stack(spacing: 12)
        installScrollableContent(content, horizontalInset: 20)

        let previous = monthButton(systemName: "chevron.left", label: String(localized: "Previous month")) { [weak self] in
            self?.viewModel.showPreviousMonth()
        }
        let next = monthButton(systemName: "chevron.right", label: String(localized: "Next month")) { [weak self] in
            self?.viewModel.showNextMonth()
        }
        monthLabel.textAlignment = .center
        let monthControls = WalletDesign.stack([previous, monthLabel, next], axis: .horizontal, spacing: 4)
        monthControls.alignment = .center

        let title = WalletDesign.label(String(localized: "Budgets"), size: 30, weight: .bold)
        title.accessibilityTraits = .header
        let header = WalletDesign.stack([title, WalletDesign.spacer(), monthControls], axis: .horizontal)
        header.alignment = .center
        content.addArrangedSubview(header)
        content.setCustomSpacing(22, after: header)

        errorLabel.isHidden = true
        content.addArrangedSubview(errorLabel)
        content.addArrangedSubview(summaryView)
        content.setCustomSpacing(16, after: summaryView)
        emptyView.isHidden = true
        content.addArrangedSubview(emptyView)
        content.addArrangedSubview(cardsStack)

        addButton.setTitle(String(localized: "+ New budget"), for: .normal)
        addButton.setTitleColor(WalletDesign.green, for: .normal)
        addButton.titleLabel?.font = WalletDesign.font(size: 17, weight: .bold)
        addButton.titleLabel?.adjustsFontForContentSizeCategory = true
        addButton.layer.cornerRadius = 17
        addButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 64).isActive = true
        addButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.onEditBudget?(nil, self.viewModel.month, self.viewModel.budgetedCategoryIDs)
        }, for: .primaryActionTriggered)
        content.addArrangedSubview(addButton)
    }

    private func renderCards(_ rows: [BudgetsViewState.Row]) {
        cardsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for row in rows {
            let card = BudgetCategoryCardView()
            card.configure(with: row)
            card.addAction(UIAction { [weak self] _ in
                guard let self, let budget = self.viewModel.budget(id: row.id) else { return }
                self.onEditBudget?(budget, self.viewModel.month, self.viewModel.budgetedCategoryIDs)
            }, for: .primaryActionTriggered)
            cardsStack.addArrangedSubview(card)
        }
    }

    private func monthButton(systemName: String, label: String, action: @escaping () -> Void) -> UIButton {
        let button = UIButton(type: .system, primaryAction: UIAction { _ in action() })
        button.setImage(UIImage(systemName: systemName), for: .normal)
        button.tintColor = WalletDesign.muted
        button.accessibilityLabel = label
        button.widthAnchor.constraint(equalToConstant: 36).isActive = true
        button.heightAnchor.constraint(equalToConstant: 44).isActive = true
        return button
    }
}

private final class DashedBorderButton: UIButton {
    private let dashedLayer = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        dashedLayer.fillColor = UIColor.clear.cgColor
        dashedLayer.lineDashPattern = [4, 4]
        dashedLayer.lineWidth = 1
        layer.addSublayer(dashedLayer)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func updateProperties() {
        super.updateProperties()
        dashedLayer.strokeColor = WalletDesign.muted.withAlphaComponent(0.6).resolvedColor(with: traitCollection).cgColor
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        dashedLayer.frame = bounds
        dashedLayer.path = UIBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), cornerRadius: layer.cornerRadius).cgPath
    }
}
