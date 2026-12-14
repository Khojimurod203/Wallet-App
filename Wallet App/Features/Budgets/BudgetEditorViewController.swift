import UIKit

final class BudgetEditorViewController: UIViewController {
    /// Called after a save or delete, or when the user cancels.
    var onFinish: (() -> Void)?

    private let viewModel: BudgetEditorViewModel
    private let categoryPicker = CategoryPickerView()
    private let limitField = UITextField()
    private let currencyLabel = WalletDesign.label(size: 22, weight: .bold, color: WalletDesign.muted)
    private let footnoteLabel = WalletDesign.label(size: 13, color: WalletDesign.muted)
    private let saveButton = WalletDesign.button(String(localized: "Save budget"))

    init(viewModel: BudgetEditorViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.leftBarButtonItem = UIBarButtonItem(systemItem: .cancel, primaryAction: UIAction { [weak self] _ in
            self?.onFinish?()
        })
        if viewModel.state.isEditingExisting {
            let deleteItem = UIBarButtonItem(systemItem: .trash, primaryAction: UIAction { [weak self] _ in self?.confirmDelete() })
            deleteItem.tintColor = .systemRed
            navigationItem.rightBarButtonItem = deleteItem
        }
        buildInterface()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !viewModel.state.isEditingExisting { limitField.becomeFirstResponder() }
    }

    override func updateProperties() {
        super.updateProperties()
        let state = viewModel.state
        title = state.title
        categoryPicker.configure(categories: state.categories, selectedID: state.selectedCategoryID)
        if limitField.text != state.limitText { limitField.text = state.limitText }
        currencyLabel.text = state.currencySymbol
        footnoteLabel.text = state.footnote
        saveButton.isEnabled = state.isSaveEnabled
    }

    private func buildInterface() {
        let content = WalletDesign.stack(spacing: 12)
        installScrollableContent(content)

        content.addArrangedSubview(WalletDesign.label(String(localized: "Category"), size: 15, weight: .bold))
        categoryPicker.onSelect = { [weak self] in self?.viewModel.selectCategory(id: $0) }
        content.addArrangedSubview(categoryPicker)
        content.setCustomSpacing(22, after: categoryPicker)

        content.addArrangedSubview(WalletDesign.label(String(localized: "Monthly limit"), size: 15, weight: .bold))
        limitField.placeholder = "0"
        limitField.keyboardType = .decimalPad
        limitField.font = WalletDesign.font(size: 28, weight: .bold, monospacedDigits: true)
        limitField.adjustsFontForContentSizeCategory = true
        limitField.textColor = WalletDesign.ink
        limitField.accessibilityLabel = String(localized: "Monthly limit")
        limitField.addAction(UIAction { [weak self] _ in
            self?.viewModel.setLimitText(self?.limitField.text ?? "")
        }, for: .editingChanged)
        currencyLabel.setContentHuggingPriority(.required, for: .horizontal)
        let fieldRow = WalletDesign.stack([limitField, currencyLabel], axis: .horizontal, spacing: 8)
        fieldRow.alignment = .center
        let fieldCard = WalletDesign.card()
        WalletDesign.embed(fieldRow, in: fieldCard, inset: 16)
        content.addArrangedSubview(fieldCard)
        content.addArrangedSubview(footnoteLabel)
        content.setCustomSpacing(22, after: footnoteLabel)

        saveButton.addAction(UIAction { [weak self] _ in self?.save() }, for: .primaryActionTriggered)
        content.addArrangedSubview(saveButton)
    }

    private func save() {
        saveButton.isEnabled = false
        Task {
            do {
                try await viewModel.save()
                onFinish?()
            } catch {
                setNeedsUpdateProperties()
                presentError(error.localizedDescription, title: String(localized: "Couldn't save"))
            }
        }
    }

    private func confirmDelete() {
        let sheet = UIAlertController(title: nil, message: String(localized: "Delete this budget? Your transactions stay unchanged."), preferredStyle: .actionSheet)
        sheet.addAction(UIAlertAction(title: String(localized: "Delete budget"), style: .destructive) { [weak self] _ in
            guard let self else { return }
            Task {
                do {
                    try await self.viewModel.delete()
                    self.onFinish?()
                } catch {
                    self.presentError(error.localizedDescription, title: String(localized: "Couldn't delete"))
                }
            }
        })
        sheet.addAction(UIAlertAction(title: String(localized: "Cancel"), style: .cancel))
        sheet.popoverPresentationController?.sourceItem = navigationItem.rightBarButtonItem
        present(sheet, animated: true)
    }
}
