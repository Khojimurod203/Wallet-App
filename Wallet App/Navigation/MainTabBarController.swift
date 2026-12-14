import UIKit

protocol MainTabBarControllerDelegate: AnyObject {
    func mainTabBarController(_ controller: MainTabBarController, didSelectAction item: TabItem)
}

final class MainTabBarController: UITabBarController, UITabBarControllerDelegate {
    weak var actionDelegate: MainTabBarControllerDelegate?

    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
        tabBar.tintColor = WalletDesign.green
        tabBar.unselectedItemTintColor = WalletDesign.muted
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = WalletDesign.surface
        appearance.shadowColor = WalletDesign.separator
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
    }

    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
        guard let item = TabItem(rawValue: viewController.tabBarItem.tag) else { return true }
        // Scan and Add are actions that open modal flows, not real tabs.
        if item == .scan || item == .add {
            actionDelegate?.mainTabBarController(self, didSelectAction: item)
            return false
        }
        return true
    }
}
