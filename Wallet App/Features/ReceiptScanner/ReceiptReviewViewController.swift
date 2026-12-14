import UIKit

/// Lets the user check and correct what was read from a receipt before saving it as an expense.
final class ReceiptReviewViewController: UIViewController {
    var onFinish: (() -> Void)?

    private let viewModel: ReceiptReviewViewModel
    private let storeField = UITextField()
    private let datePicker = UIDatePicker()
    private let totalField = UITextField()
    private let currencyLabel = WalletDesign.label(size: 20, weight: .bold, color: WalletDesign.muted)
    private let warningLabel = WalletDesign.label(size: 13, weight: .semibold, color: WalletDesign.orange)
    private let categoryPicker = CategoryPickerView()
    private let accountPicker = AccountPickerView()
    private let itemsTitle = WalletDesign.label(size: 15, weight: .bold)
    private let itemsCard = WalletDesign.card()
    private let itemsList = WalletDesign.stack(spacing: 10)
    private let saveButton = WalletDesign.button(String(localized: "Save expense"))

    init(viewModel: ReceiptReviewViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = String(localized: "Review receipt")
        buildInterface()
        Task { await viewModel.load() }
    }

    override func updateProperties() {
        super.updateProperties()
        let state = viewModel.state
        if !storeField.isFirstResponder { storeField.text = state.store }
        if !totalField.isFirstResponder { totalField.text = state.totalText }
        if datePicker.date != state.date { datePicker.date = state.date }
        currencyLabel.text = state.currencySymbol
        warningLabel.text = state.mismatchWarning
        warningLabel.isHidden = state.mismatchWarning == nil
        categoryPicker.configure(categories: state.categories, selectedID: state.selectedCategoryID)
        accountPicker.configure(options: state.accounts, selectedID: state.selectedAccountID)
        itemsTitle.text = state.itemsTitle
        itemsTitle.isHidden = state.items.isEmpty
        itemsCard.isHidden = state.items.isEmpty
        saveButton.isEnabled = state.isSaveEnabled
    }

    private func buildInterface() {
        let content = WalletDesign.stack(spacing: 12)
        installScrollableContent(content)

        storeField.placeholder = String(localized: "Store")
        storeField.font = WalletDesign.font(size: 20, weight: .bold)
        storeField.adjustsFontForContentSizeCategory = true
        storeField.textColor = WalletDesign.ink
        storeField.autocapitalizationType = .words
        storeField.returnKeyType = .done
        storeField.accessibilityLabel = String(localized: "Store")
        storeField.addAction(UIAction { [weak self] _ in
            self?.viewModel.setStore(self?.storeField.text ?? "")
        }, for: .editingChanged)
        storeField.addAction(UIAction { [weak self] _ in self?.storeField.resignFirstResponder() }, for: .editingDidEndOnExit)

        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .compact
        datePicker.maximumDate = .now
        datePicker.tintColor = WalletDesign.green
        datePicker.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.viewModel.setDate(self.datePicker.date)
        }, for: .valueChanged)
        let dateRow = WalletDesign.stack([WalletDesign.label(String(localized: "Date"), size: 15, color: WalletDesign.muted), WalletDesign.spacer(), datePicker], axis: .horizontal)
        dateRow.alignment = .center

        totalField.keyboardType = .decimalPad
        totalField.font = WalletDesign.font(size: 28, weight: .bold, monospacedDigits: true)
        totalField.adjustsFontForContentSizeCategory = true
        totalField.textColor = WalletDesign.ink
        totalField.textAlignment = .right
        totalField.accessibilityLabel = String(localized: "Total")
        totalField.addAction(UIAction { [weak self] _ in
            self?.viewModel.setTotalText(self?.totalField.text ?? "")
        }, for: .editingChanged)
        currencyLabel.setContentHuggingPriority(.required, for: .horizontal)
        let totalRow = WalletDesign.stack([WalletDesign.label(String(localized: "Total"), size: 15, color: WalletDesign.muted), totalField, currencyLabel], axis: .horizontal, spacing: 8)
        totalRow.alignment = .center

        let divider = UIView()
        divider.backgroundColor = WalletDesign.separator
        divider.heightAnchor.constraint(equalToConstant: 1).isActive = true
        let detailsCard = WalletDesign.card()
        WalletDesign.embed(WalletDesign.stack([storeField, dateRow, divider, totalRow], spacing: 12), in: detailsCard, inset: 16)
        content.addArrangedSubview(detailsCard)
        warningLabel.isHidden = true
        content.addArrangedSubview(warningLabel)
        content.setCustomSpacing(20, after: warningLabel)

        content.addArrangedSubview(WalletDesign.label(String(localized: "Category"), size: 15, weight: .bold))
        categoryPicker.onSelect = { [weak self] in self?.viewModel.selectCategory(id: $0) }
        content.addArrangedSubview(categoryPicker)
        content.setCustomSpacing(20, after: categoryPicker)

        content.addArrangedSubview(WalletDesign.label(String(localized: "Paid with"), size: 15, weight: .bold))
        accountPicker.onSelect = { [weak self] in self?.viewModel.selectAccount(id: $0) }
        content.addArrangedSubview(accountPicker)
        content.setCustomSpacing(20, after: accountPicker)

        content.addArrangedSubview(itemsTitle)
        for item in viewModel.state.items {
            let row = ReceiptItemRowView()
            row.configure(with: item)
            itemsList.addArrangedSubview(row)
        }
        WalletDesign.embed(itemsList, in: itemsCard)
        content.addArrangedSubview(itemsCard)
        content.setCustomSpacing(20, after: itemsCard)

        saveButton.addAction(UIAction { [weak self] _ in self?.save() }, for: .primaryActionTriggered)
        content.addArrangedSubview(saveButton)
    }

    private func save() {
        view.endEditing(true)
        saveButton.isEnabled = false
        Task {
            do {
                try await viewModel.save()
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                onFinish?()
            } catch {
                setNeedsUpdateProperties()
                presentError(error.localizedDescription, title: String(localized: "Couldn't save"))
            }
        }
    }
}
