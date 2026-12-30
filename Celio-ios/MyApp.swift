import SwiftUI
import UIKit

/// A small UIKit shell around the SwiftUI app. It's here for one reason: the clock and battery
/// have to turn white on the green card, and SwiftUI has no setting for that.
@main
final class MyApp: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        window.rootViewController = StageController()
        window.makeKeyAndVisible()
        self.window = window
    }
}

final class StageController: UIHostingController<ContentView> {
    private let exchange = Exchange()

    init() { super.init(rootView: ContentView(exchange: exchange)) }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("Celio has no storyboard.") }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        switch exchange.screen {
        case .card where exchange.isBright: .darkContent
        case .card where exchange.isCardPulled: .default
        case .opening, .welcome, .card, .answers: .lightContent
        case .home, .questions, .note: .default
        }
    }

    override var preferredStatusBarUpdateAnimation: UIStatusBarAnimation { .fade }

    /// Staff read the card as a full page, so the line at the bottom steps aside.
    override var prefersHomeIndicatorAutoHidden: Bool { exchange.screen == .card }

    /// Runs again whenever something it read changes.
    override func updateProperties() {
        super.updateProperties()
        _ = (exchange.screen, exchange.isBright, exchange.isCardPulled)
        UIView.animate(withDuration: 0.3) { self.setNeedsStatusBarAppearanceUpdate() }
        setNeedsUpdateOfHomeIndicatorAutoHidden()
    }
}
