import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {}

/// Named in Info.plist. iOS makes one of these for the app's window.
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        window.rootViewController = ToysViewController()
        window.makeKeyAndVisible()
        self.window = window
    }
}
