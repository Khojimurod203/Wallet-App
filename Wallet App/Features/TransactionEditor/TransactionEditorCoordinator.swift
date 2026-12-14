import UIKit

final class TransactionEditorCoordinator {
    private let container: AppContainer

    init(container: AppContainer) {
        self.container = container
    }

    /// Builds the editor in its own navigation controller, ready to present modally.
    /// Pass `transaction` to edit it, or `nil` to add a new one.
    func start(transaction: Transaction? = nil) -> UIViewController {
        let viewModel = TransactionEditorViewModel(
            transactionRepository: container.transactionRepository,
            accountRepository: container.accountRepository,
            transaction: transaction
        )
        let editor = TransactionEditorViewController(viewModel: viewModel)
        let navigation = UINavigationController(rootViewController: editor)
        editor.onFinish = { [weak navigation] in
            navigation?.dismiss(animated: true)
        }
        return navigation
    }
}
