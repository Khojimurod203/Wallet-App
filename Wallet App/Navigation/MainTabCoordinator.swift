import UIKit

final class MainTabCoordinator: MainTabBarControllerDelegate {
    private let container: AppContainer
    private weak var tabBarController: MainTabBarController?

    init(container: AppContainer) {
        self.container = container
    }

    func start() -> UIViewController {
        let controller = MainTabBarController()
        controller.actionDelegate = self
        controller.viewControllers = TabItem.allCases.map(makeController)
        tabBarController = controller
        return controller
    }

    func mainTabBarController(_ controller: MainTabBarController, didSelectAction item: TabItem) {
        switch item {
        case .scan: showReceiptScanner()
        case .add: showTransactionEditor(for: nil)
        case .home, .history, .budgets: break
        }
    }

    // MARK: Flows

    private func showTransactionEditor(for transaction: Transaction?) {
        let editor = TransactionEditorCoordinator(container: container).start(transaction: transaction)
        tabBarController?.present(editor, animated: true)
    }

    private func showReceiptScanner() {
        let coordinator = ReceiptScannerCoordinator(container: container)
        coordinator.onEnterManually = { [weak self] in
            self?.showTransactionEditor(for: nil)
        }
        tabBarController?.present(coordinator.start(), animated: true)
    }

    private func showBudgetEditor(budget: Budget?, month: Date, budgetedCategoryIDs: Set<UUID>) {
        let viewModel = BudgetEditorViewModel(
            budgetRepository: container.budgetRepository,
            budget: budget,
            month: month,
            budgetedCategoryIDs: budgetedCategoryIDs
        )
        let editor = BudgetEditorViewController(viewModel: viewModel)
        let navigation = UINavigationController(rootViewController: editor)
        editor.onFinish = { [weak navigation] in navigation?.dismiss(animated: true) }
        tabBarController?.present(navigation, animated: true)
    }

    private func showHistory() {
        tabBarController?.selectedIndex = TabItem.history.rawValue
    }

    // MARK: Tabs

    private func makeController(for item: TabItem) -> UIViewController {
        let root: UIViewController
        switch item {
        case .home:
            let home = HomeViewController(viewModel: HomeViewModel(
                accountRepository: container.accountRepository,
                transactionRepository: container.transactionRepository
            ))
            home.onShowAllTransactions = { [weak self] in self?.showHistory() }
            home.onSelectTransaction = { [weak self] in self?.showTransactionEditor(for: $0) }
            home.onAddTransaction = { [weak self] in self?.showTransactionEditor(for: nil) }
            root = home
        case .history:
            let history = HistoryViewController(viewModel: HistoryViewModel(
                accountRepository: container.accountRepository,
                transactionRepository: container.transactionRepository
            ))
            history.onSelectTransaction = { [weak self] in self?.showTransactionEditor(for: $0) }
            root = history
        case .budgets:
            let budgets = BudgetsViewController(viewModel: BudgetsViewModel(
                budgetRepository: container.budgetRepository,
                transactionRepository: container.transactionRepository
            ))
            budgets.onEditBudget = { [weak self] in self?.showBudgetEditor(budget: $0, month: $1, budgetedCategoryIDs: $2) }
            root = budgets
        case .scan, .add:
            // Placeholders: these tabs open modal flows instead of switching tabs.
            root = UIViewController()
        }
        root.tabBarItem = UITabBarItem(title: item.title, image: item.image, tag: item.rawValue)
        return UINavigationController(rootViewController: root)
    }
}
