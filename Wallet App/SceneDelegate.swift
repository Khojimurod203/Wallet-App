import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private var appCoordinator: AppCoordinator?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // The UI is built in code: the app coordinator creates the window's root view controller.
        guard let windowScene = (scene as? UIWindowScene) else { return }

        let window = UIWindow(windowScene: windowScene)
        let container = AppContainer()
        let coordinator = AppCoordinator(window: window, container: container)
        self.window = window
        appCoordinator = coordinator
        coordinator.start()
    }
}
