import UIKit
import PhotosUI
import VisionKit

final class ReceiptScannerViewController: UIViewController {
    var onReceiptRecognized: ((Receipt) -> Void)?
    var onEnterManually: (() -> Void)?
    var onCancel: (() -> Void)?

    private let viewModel: ReceiptScannerViewModel
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let statusLabel = WalletDesign.label(size: 14, weight: .semibold, color: WalletDesign.nightSecondaryText)
    private let buttons = WalletDesign.stack(spacing: 12)

    init(viewModel: ReceiptScannerViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .dark
        view.backgroundColor = WalletDesign.night
        title = String(localized: "Scan receipt")
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationItem.leftBarButtonItem = UIBarButtonItem(systemItem: .cancel, primaryAction: UIAction { [weak self] _ in
            self?.onCancel?()
        })
        buildInterface()
    }

    override func updateProperties() {
        super.updateProperties()
        switch viewModel.phase {
        case .idle:
            activityIndicator.stopAnimating()
            statusLabel.text = String(localized: "Flatten the receipt and keep the whole thing in view.")
            statusLabel.textColor = WalletDesign.nightSecondaryText
            buttons.isUserInteractionEnabled = true
            buttons.alpha = 1
        case .processing:
            activityIndicator.startAnimating()
            statusLabel.text = String(localized: "Reading receipt…")
            statusLabel.textColor = .white
            buttons.isUserInteractionEnabled = false
            buttons.alpha = 0.4
        case .failed(let message):
            activityIndicator.stopAnimating()
            statusLabel.text = message
            statusLabel.textColor = UIColor(red: 1, green: 0.6, blue: 0.45, alpha: 1)
            buttons.isUserInteractionEnabled = true
            buttons.alpha = 1
        }
        UIAccessibility.post(notification: .layoutChanged, argument: statusLabel)
    }

    private func buildInterface() {
        let icon = UIImageView(image: UIImage(systemName: "doc.text.viewfinder"))
        icon.tintColor = WalletDesign.brightGreen
        icon.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 64, weight: .light)
        icon.contentMode = .scaleAspectFit

        let title = WalletDesign.label(String(localized: "Scan a receipt"), size: 24, weight: .bold, color: .white)
        title.textAlignment = .center
        title.accessibilityTraits = .header
        let message = WalletDesign.label(
            String(localized: "We'll read the store, the items and the total, then you can check everything before saving."),
            size: 15,
            color: WalletDesign.nightSecondaryText
        )
        message.textAlignment = .center
        statusLabel.textAlignment = .center
        activityIndicator.color = .white
        activityIndicator.hidesWhenStopped = true

        if VNDocumentCameraViewController.isSupported {
            let camera = WalletDesign.button(String(localized: "Scan with camera"))
            camera.configuration?.image = UIImage(systemName: "camera")
            camera.configuration?.imagePadding = 8
            camera.addAction(UIAction { [weak self] _ in self?.presentDocumentCamera() }, for: .primaryActionTriggered)
            buttons.addArrangedSubview(camera)
        }
        let photo = WalletDesign.button(String(localized: "Choose a photo"), color: UIColor(white: 1, alpha: 0.14))
        photo.configuration?.image = UIImage(systemName: "photo.on.rectangle")
        photo.configuration?.imagePadding = 8
        photo.addAction(UIAction { [weak self] _ in self?.presentPhotoPicker() }, for: .primaryActionTriggered)
        buttons.addArrangedSubview(photo)

        var manual = UIButton.Configuration.plain()
        manual.title = String(localized: "Enter manually instead")
        manual.baseForegroundColor = WalletDesign.brightGreen
        buttons.addArrangedSubview(UIButton(configuration: manual, primaryAction: UIAction { [weak self] _ in
            self?.onEnterManually?()
        }))

        let content = WalletDesign.stack([icon, title, message, activityIndicator, statusLabel, buttons], spacing: 16)
        content.setCustomSpacing(28, after: statusLabel)
        content.translatesAutoresizingMaskIntoConstraints = false
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(content)
        view.addSubview(scroll)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 40),
            content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -24),
            content.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 32),
            content.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -32)
        ])
    }

    private func presentDocumentCamera() {
        let camera = VNDocumentCameraViewController()
        camera.delegate = self
        present(camera, animated: true)
    }

    private func presentPhotoPicker() {
        var configuration = PHPickerConfiguration()
        configuration.filter = .images
        configuration.selectionLimit = 1
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    private func process(_ image: UIImage) {
        Task {
            if let receipt = await viewModel.process(image) {
                onReceiptRecognized?(receipt)
            }
        }
    }
}

extension ReceiptScannerViewController: VNDocumentCameraViewControllerDelegate {
    func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
        controller.dismiss(animated: true)
        guard scan.pageCount > 0 else { return }
        process(scan.imageOfPage(at: 0))
    }

    func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
        controller.dismiss(animated: true)
    }

    func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
        controller.dismiss(animated: true)
        viewModel.reportFailure(error.localizedDescription)
    }
}

extension ReceiptScannerViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let provider = results.first?.itemProvider else { return }
        Task {
            guard let image = await Self.loadImage(from: provider) else {
                viewModel.reportFailure(ReceiptScanError.unreadableImage.localizedDescription)
                return
            }
            process(image)
        }
    }

    private static func loadImage(from provider: NSItemProvider) async -> UIImage? {
        guard provider.canLoadObject(ofClass: UIImage.self) else { return nil }
        return await withCheckedContinuation { continuation in
            provider.loadObject(ofClass: UIImage.self) { object, _ in
                continuation.resume(returning: object as? UIImage)
            }
        }
    }
}
