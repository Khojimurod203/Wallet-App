import UIKit

enum TabItem: Int, CaseIterable {
    case home
    case history
    case scan
    case add
    case budgets

    var title: String {
        switch self {
        case .home: String(localized: "Home")
        case .history: String(localized: "History")
        case .scan: String(localized: "Scan")
        case .add: String(localized: "Add")
        case .budgets: String(localized: "Budgets")
        }
    }

    var image: UIImage? {
        switch self {
        case .home: UIImage(systemName: "house")
        case .history: UIImage(systemName: "clock")
        case .scan:
            // The scan action is the centerpiece of the tab bar, so it gets a filled symbol.
            UIImage(systemName: "viewfinder.circle.fill")
        case .add: UIImage(systemName: "plus.circle")
        case .budgets: UIImage(systemName: "chart.pie")
        }
    }
}
