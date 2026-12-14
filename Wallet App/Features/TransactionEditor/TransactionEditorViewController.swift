import UIKit

final class TransactionEditorViewController: UIViewController {
    /// Called after a successful save or delete, or when the user cancels.
    var onFinish: (() -> Void)?

    private let viewModel: TransactionEditorViewModel
    private let typeControl = UISegmentedControl(items: [String(localized: "Expense"), String(localized: "Income")])
    private let amountView = AmountInputView()
    private let categoryPicker = CategoryPickerView()
    private let accountPicker = AccountPickerView()
    private let datePicker = UIDatePicker()
    private let noteButton = UIButton(configuration: .plain())
    private let keypad = NumericKeypadView()
    private let saveButton = WalletDesign.button("")
    private var isSaving = false

    init(viewModel: TransactionEditorViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = WalletDesign.canvas
        navigationItem.leftBarButtonItem = UIBarButtonItem(systemItem: .cancel, primaryAction: UIAction { [weak self] _ in
            self?.onFinish?()
        })
        if viewModel.state.isEditingExisting {
            let deleteItem = UIBarButtonItem(systemItem: .trash, primaryAction: UIAction { [weak self] _ in self?.confirmDelete() })
            deleteItem.tintColor = .systemRed
            navigationItem.rightBarButtonItem = deleteItem
        }
        buildInterface()
        Task { await viewModel.load() }
    }

    override func updateProperties() {
        super.updateProperties()
        let state = viewModel.state
        title = state.title
        typeControl.selectedSegmentIndex = state.type == .expense ? 0 : 1
        amountView.configure(amount: state.amountText, detail: state.detailText, type: state.type, isZero: state.isAmountZero)
        categoryPicker.configure(categories: state.categories, selectedID: state.selectedCategoryID)
        accountPicker.configure(options: state.accounts, selectedID: state.selectedAccountID)
        if datePicker.date != state.date { datePicker.date = state.date }
        noteButton.configuration?.title = state.note.isEmpty ? String(localized: "Add note") : state.note
        noteButton.configuration?.image = UIImage(systemName: state.note.isEmpty ? "square.and.pencil" : "note.text")
        saveButton.configuration?.title = state.saveTitle
        saveButton.isEnabled = state.isSaveEnabled && !isSaving
    }

    private func buildInterface() {
        let content = WalletDesign.stack(spacing: 14)
        installScrollableContent(content)

        typeControl.selectedSegmentTintColor = WalletDesign.ink
        typeControl.setTitleTextAttributes([.foregroundColor: WalletDesign.inkContrast], for: .selected)
        typeControl.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.viewModel.setType(self.typeControl.selectedSegmentIndex == 0 ? .expense : .income)
        }, for: .valueChanged)
        content.addArrangedSubview(typeControl)
        content.addArrangedSubview(amountView)

        categoryPicker.onSelect = { [weak self] in self?.viewModel.selectCategory(id: $0) }
        content.addArrangedSubview(categoryPicker)

        accountPicker.onSelect = { [weak self] in self?.viewModel.selectAccount(id: $0) }
        content.addArrangedSubview(accountPicker)

        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .compact
        datePicker.maximumDate = .now
        datePicker.tintColor = WalletDesign.green
        datePicker.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.viewModel.setDate(self.datePicker.date)
        }, for: .valueChanged)
        noteButton.configuration?.baseForegroundColor = WalletDesign.green
        noteButton.configuration?.imagePadding = 6
        noteButton.configuration?.titleLineBreakMode = .byTruncatingTail
        noteButton.addAction(UIAction { [weak self] _ in self?.editNote() }, for: .primaryActionTriggered)
        let options = WalletDesign.stack([datePicker, WalletDesign.spacer(), noteButton], axis: .horizontal, spacing: 14)
        options.alignment = .center
        content.addArrangedSubview(options)

        keypad.onKey = { [weak self] in self?.viewModel.press($0) }
        content.addArrangedSubview(keypad)

        saveButton.addAction(UIAction { [weak self] _ in self?.save() }, for: .primaryActionTriggered)
        content.addArrangedSubview(saveButton)
    }

    private func editNote() {
        let alert = UIAlertController(title: String(localized: "Note"), message: nil, preferredStyle: .alert)
        alert.addTextField { [viewModel] field in
            field.text = viewModel.state.note
            field.placeholder = String(localized: "e.g. Biedronka")
            field.autocapitalizationType = .sentences
            field.clearButtonMode = .whileEditing
        }
        alert.addAction(UIAlertAction(title: String(localized: "Cancel"), style: .cancel))
        alert.addAction(UIAlertAction(title: String(localized: "Done"), style: .default) { [weak self, weak alert] _ in
            self?.viewModel.setNote(alert?.textFields?.first?.text ?? "")
        })
        present(alert, animated: true)
    }

    private func save() {
        guard !isSaving else { return }
        isSaving = true
        setNeedsUpdateProperties()
        Task {
            defer {
                isSaving = false
                setNeedsUpdateProperties()
            }
            do {
                try await viewModel.save()
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                onFinish?()
            } catch {
                presentError(error.localizedDescription, title: String(localized: "Couldn't save"))
            }
        }
    }

    private func confirmDelete() {
        let sheet = UIAlertController(title: nil, message: String(localized: "Delete this transaction?"), preferredStyle: .actionSheet)
        sheet.addAction(UIAlertAction(title: String(localized: "Delete"), style: .destructive) { [weak self] _ in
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
