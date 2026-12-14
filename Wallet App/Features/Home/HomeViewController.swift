import UIKit

final class HomeViewController: UIViewController {
    var onShowAllTransactions: (() -> Void)?
    var onSelectTransaction: ((Transaction) -> Void)?
    var onAddTransaction: (() -> Void)?

    private let viewModel: HomeViewModel
    private let header = BalanceHeaderView()
    private let accountsStack = WalletDesign.stack(axis: .horizontal, spacing: 10)
    private let summaryView = MonthlySummaryView()
    private let recentCard = WalletDesign.card()
    private let recentList = WalletDesign.stack(spacing: 14)
    private let emptyView = EmptyStateView(
        symbolName: "list.bullet.rectangle",
        title: String(localized: "No transactions yet"),
        message: String(localized: "Tap Add or Scan to record your first expense.")
    )
    private let errorLabel = WalletDesign.label(size: 13, weight: .semibold, color: WalletDesign.orange)
    private var renderedAccounts: [HomeViewState.AccountCard] = []
    private var renderedRecent: [TransactionRowModel] = []
    private var renderedHasLoaded = false

    init(viewModel: HomeViewModel) {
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
        header.configure(date: state.dateText, greeting: state.greeting, balance: state.balanceText)
        summaryView.configure(with: state.summary)
        errorLabel.text = state.errorMessage
        errorLabel.isHidden = state.errorMessage == nil

        if state.accounts != renderedAccounts {
            renderedAccounts = state.accounts
            renderAccounts(state.accounts)
        }
        if state.recentTransactions != renderedRecent || state.hasLoaded != renderedHasLoaded {
            renderedRecent = state.recentTransactions
            renderedHasLoaded = state.hasLoaded
            renderRecent(state.recentTransactions, hasLoaded: state.hasLoaded)
        }
    }

    private func buildInterface() {
        let content = WalletDesign.stack(spacing: 14)
        installScrollableContent(content)

        errorLabel.isHidden = true
        content.addArrangedSubview(errorLabel)
        content.addArrangedSubview(header)
        accountsStack.distribution = .fillEqually
        content.addArrangedSubview(accountsStack)
        content.addArrangedSubview(summaryView)

        var seeAll = UIButton.Configuration.plain()
        seeAll.title = String(localized: "See all")
        seeAll.baseForegroundColor = WalletDesign.green
        seeAll.contentInsets = .zero
        let seeAllButton = UIButton(configuration: seeAll, primaryAction: UIAction { [weak self] _ in
            self?.onShowAllTransactions?()
        })
        let recentTitle = WalletDesign.label(String(localized: "Recent"), size: 17, weight: .bold)
        recentTitle.accessibilityTraits = .header
        content.addArrangedSubview(WalletDesign.stack([recentTitle, WalletDesign.spacer(), seeAllButton], axis: .horizontal))

        WalletDesign.embed(recentList, in: recentCard, inset: 12)
        content.addArrangedSubview(recentCard)
    }

    private func renderAccounts(_ accounts: [HomeViewState.AccountCard]) {
        accountsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for account in accounts {
            let card = AccountCardView()
            card.configure(with: account)
            card.addAction(UIAction { [weak self] _ in self?.promptForBalance(of: account) }, for: .primaryActionTriggered)
            accountsStack.addArrangedSubview(card)
        }
    }

    private func renderRecent(_ rows: [TransactionRowModel], hasLoaded: Bool) {
        recentList.arrangedSubviews.forEach { $0.removeFromSuperview() }
        guard !rows.isEmpty else {
            if hasLoaded {
                recentList.addArrangedSubview(emptyView)
                var add = UIButton.Configuration.tinted()
                add.title = String(localized: "Add transaction")
                add.baseForegroundColor = WalletDesign.green
                add.baseBackgroundColor = WalletDesign.green
                recentList.addArrangedSubview(UIButton(configuration: add, primaryAction: UIAction { [weak self] _ in
                    self?.onAddTransaction?()
                }))
            }
            return
        }
        for row in rows {
            let rowView = TransactionRowView()
            rowView.configure(with: row)
            rowView.onTap = { [weak self] in
                guard let self, let transaction = self.viewModel.transaction(id: row.id) else { return }
                self.onSelectTransaction?(transaction)
            }
            recentList.addArrangedSubview(rowView)
        }
    }

    private func promptForBalance(of account: HomeViewState.AccountCard) {
        let alert = UIAlertController(
            title: String(localized: "Set \(account.name) balance"),
            message: String(localized: "Enter how much is in this account right now. Your transactions stay unchanged."),
            preferredStyle: .alert
        )
        alert.addTextField { [viewModel] field in
            field.keyboardType = .decimalPad
            field.text = viewModel.editableBalance(for: account.id)
            field.clearButtonMode = .whileEditing
        }
        alert.addAction(UIAlertAction(title: String(localized: "Cancel"), style: .cancel))
        alert.addAction(UIAlertAction(title: String(localized: "Save"), style: .default) { [weak self, weak alert] _ in
            guard let self, let text = alert?.textFields?.first?.text else { return }
            Task {
                do {
                    if try await !self.viewModel.setCurrentBalance(text, for: account.id) {
                        self.presentError(String(localized: "Enter an amount like 1250,00."), title: String(localized: "Invalid amount"))
                    }
                } catch {
                    self.presentError(error.localizedDescription)
                }
            }
        })
        present(alert, animated: true)
    }
}
