import UIKit

/// Scan (camera or photo) → review → save, inside one modal navigation controller.
final class ReceiptScannerCoordinator {
    /// Called after the scanner is dismissed because the user chose to type the expense in.
    var onEnterManually: (() -> Void)?

    private let container: AppContainer
    private weak var navigationController: UINavigationController?

    init(container: AppContainer) {
        self.container = container
    }

    func start() -> UIViewController {
        let scanner = ReceiptScannerViewController(viewModel: ReceiptScannerViewModel())
        let navigation = UINavigationController(rootViewController: scanner)
        navigationController = navigation

        // The closures keep this coordinator alive for as long as the flow is on screen.
        scanner.onCancel = { [self] in
            navigationController?.dismiss(animated: true)
        }
        scanner.onEnterManually = { [self] in
            navigationController?.dismiss(animated: true) { [onEnterManually] in onEnterManually?() }
        }
        scanner.onReceiptRecognized = { [self] receipt in
            showReview(of: receipt)
        }
        return navigation
    }

    private func showReview(of receipt: Receipt) {
        let viewModel = ReceiptReviewViewModel(
            receipt: receipt,
            transactionRepository: container.transactionRepository,
            accountRepository: container.accountRepository
        )
        let review = ReceiptReviewViewController(viewModel: viewModel)
        review.onFinish = { [weak navigation = navigationController] in
            navigation?.dismiss(animated: true)
        }
        navigationController?.pushViewController(review, animated: true)
    }
}
