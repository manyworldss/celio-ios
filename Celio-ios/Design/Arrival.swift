import SwiftUI

extension EnvironmentValues {
    /// Whether the screen this view belongs to is the one being shown.
    @Entry var isOnScreen = false
    @Entry var isCompact = false
}

/// Pieces of a screen rise into place one after another when it opens.
/// With Reduce Motion they only fade.
private struct Arrival: ViewModifier {
    let order: Double
    let distance: CGFloat
    @Environment(\.isOnScreen) private var isOnScreen
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(isOnScreen ? 1 : 0)
            .offset(y: isOnScreen || reduceMotion ? 0 : distance)
            // Leaving, the whole screen fades at once. The pieces reset after that, out of sight.
            .animation(isOnScreen ? .arrive.delay(0.08 + min(order, 6) * 0.032) : .linear(duration: 0.01).delay(0.15),
                       value: isOnScreen)
    }
}

/// One screen's worth of views. All of them stay in place, and only one is shown.
private struct ScreenLayer: ViewModifier {
    let isShown: Bool
    /// How much of it shows from behind a card that's being pulled away.
    let peek: Double

    func body(content: Content) -> some View {
        content
            .environment(\.isOnScreen, isShown || peek > 0)
            .opacity(isShown ? 1 : peek)
            .animation(isShown ? .easeOut(duration: 0.2).delay(0.07) : .easeOut(duration: 0.13), value: isShown)
            .animation(.easeOut(duration: 0.2), value: peek > 0)
            .allowsHitTesting(isShown)
            .accessibilityHidden(!isShown)
    }
}

extension View {
    func arrives(_ order: Double, from distance: CGFloat = 14) -> some View {
        modifier(Arrival(order: order, distance: distance))
    }

    func layer(isShown: Bool, peek: Double = 0) -> some View {
        modifier(ScreenLayer(isShown: isShown, peek: peek))
    }
}

extension AnyTransition {
    /// Words that change in place, such as another language: the old ones fade, the new ones rise.
    static func words(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .asymmetric(
            insertion: .offset(y: 14).combined(with: .opacity).animation(.arrive.delay(0.08)),
            removal: .opacity.animation(.easeOut(duration: 0.13)))
    }

    /// The next question comes in from the right, and the one before it from the left.
    static func turn(_ direction: Double, reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .asymmetric(
            insertion: .offset(x: 48 * direction).combined(with: .opacity).animation(.arrive.delay(0.04)),
            removal: .offset(x: -29 * direction).combined(with: .opacity).animation(.easeOut(duration: 0.17)))
    }
}
