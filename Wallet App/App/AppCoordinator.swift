import UIKit

final class AppCoordinator {
    private let window: UIWindow
    private let container: AppContainer
    private var mainTabCoordinator: MainTabCoordinator?

    init(window: UIWindow, container: AppContainer) {
        self.window = window
        self.container = container
    }

    func start() {
        let coordinator = MainTabCoordinator(container: container)
        mainTabCoordinator = coordinator
        window.rootViewController = coordinator.start()
        window.makeKeyAndVisible()
    }
}
