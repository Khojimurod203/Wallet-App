import UIKit

final class HistoryViewController: UIViewController {
    var onSelectTransaction: ((Transaction) -> Void)?

    private typealias DataSource = UICollectionViewDiffableDataSource<HistoryViewState.SectionHeader, TransactionRowModel>
    private typealias Snapshot = NSDiffableDataSourceSnapshot<HistoryViewState.SectionHeader, TransactionRowModel>

    private let viewModel: HistoryViewModel
    private let filterView = HistoryFilterView()
    private let emptyView = EmptyStateView()
    private let errorLabel = WalletDesign.label(size: 13, weight: .semibold, color: WalletDesign.orange)
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
    private lazy var dataSource = makeDataSource()
    private var hasAppliedSnapshot = false

    init(viewModel: HistoryViewModel) {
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

        filterView.typeFilter.titles = state.typeFilterTitles
        filterView.typeFilter.setSelectedIndex(state.selectedTypeIndex)
        filterView.accountFilter.titles = state.accountFilterTitles
        filterView.accountFilter.setSelectedIndex(state.selectedAccountIndex)
        errorLabel.text = state.errorMessage
        errorLabel.isHidden = state.errorMessage == nil

        var snapshot = Snapshot()
        for section in state.sections {
            snapshot.appendSections([section.header])
            snapshot.appendItems(section.rows, toSection: section.header)
        }
        dataSource.apply(snapshot, animatingDifferences: hasAppliedSnapshot)
        hasAppliedSnapshot = state.hasLoaded

        if state.hasAnyTransactions {
            emptyView.configure(symbolName: "line.3.horizontal.decrease.circle", title: String(localized: "Nothing matches these filters"), message: "")
        } else {
            emptyView.configure(symbolName: "clock", title: String(localized: "No transactions yet"), message: String(localized: "Everything you add or scan will show up here."))
        }
        emptyView.isHidden = !state.hasLoaded || !state.sections.isEmpty
    }

    private func buildInterface() {
        view.backgroundColor = WalletDesign.canvas

        let title = WalletDesign.label(String(localized: "History"), size: 30, weight: .bold)
        title.accessibilityTraits = .header
        errorLabel.isHidden = true
        filterView.typeFilter.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.viewModel.selectTypeFilter(at: self.filterView.typeFilter.selectedIndex)
        }, for: .valueChanged)
        filterView.accountFilter.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.viewModel.selectAccountFilter(at: self.filterView.accountFilter.selectedIndex)
        }, for: .valueChanged)

        let header = WalletDesign.stack([title, errorLabel, filterView], spacing: 12)
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)

        collectionView.backgroundColor = .clear
        collectionView.delegate = self
        collectionView.backgroundView = emptyView
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            header.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            header.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            collectionView.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 4),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func makeLayout() -> UICollectionViewLayout {
        var configuration = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
        configuration.backgroundColor = .clear
        configuration.headerMode = .supplementary
        configuration.separatorConfiguration.color = WalletDesign.separator
        configuration.trailingSwipeActionsConfigurationProvider = { [weak self] indexPath in
            guard let self, let row = self.dataSource.itemIdentifier(for: indexPath) else { return nil }
            let delete = UIContextualAction(style: .destructive, title: String(localized: "Delete")) { _, _, completion in
                Task {
                    do {
                        try await self.viewModel.delete(id: row.id)
                        completion(true)
                    } catch {
                        completion(false)
                        self.presentError(error.localizedDescription)
                    }
                }
            }
            delete.image = UIImage(systemName: "trash")
            return UISwipeActionsConfiguration(actions: [delete])
        }
        return UICollectionViewCompositionalLayout.list(using: configuration)
    }

    private func makeDataSource() -> DataSource {
        let cellRegistration = UICollectionView.CellRegistration<TransactionCell, TransactionRowModel> { cell, _, row in
            cell.configure(with: row)
        }
        let headerRegistration = UICollectionView.SupplementaryRegistration<TransactionDateHeaderView>(
            elementKind: UICollectionView.elementKindSectionHeader
        ) { [weak self] header, _, indexPath in
            guard let section = self?.dataSource.sectionIdentifier(for: indexPath.section) else { return }
            header.configure(with: section)
        }
        let dataSource = DataSource(collectionView: collectionView) { collectionView, indexPath, row in
            collectionView.dequeueConfiguredReusableCell(using: cellRegistration, for: indexPath, item: row)
        }
        dataSource.supplementaryViewProvider = { collectionView, _, indexPath in
            collectionView.dequeueConfiguredReusableSupplementary(using: headerRegistration, for: indexPath)
        }
        return dataSource
    }
}

extension HistoryViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        guard let row = dataSource.itemIdentifier(for: indexPath),
              let transaction = viewModel.transaction(id: row.id)
        else { return }
        onSelectTransaction?(transaction)
    }
}
