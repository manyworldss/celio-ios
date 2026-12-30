import SwiftUI

/// The whole app is one stage. A green card and a plate move between screens,
/// and whatever is on the card is what the other person reads or hears.
struct StageView: View {
    @Environment(Exchange.self) private var exchange
    @Environment(Voice.self) private var voice

    @State private var layout = StageLayout()
    @State private var pull: CGFloat = 0

    let start: () -> Void

    var body: some View {
        GeometryReader { proxy in
            let safeArea = proxy.safeAreaInsets
            let size = CGSize(width: proxy.size.width + safeArea.leading + safeArea.trailing,
                              height: proxy.size.height + safeArea.top + safeArea.bottom)
            stage
                .onChange(of: size, initial: true) { layout.fit(size, safeArea: safeArea) }
                .onChange(of: safeArea) { layout.fit(size, safeArea: safeArea) }
                .ignoresSafeArea()
        }
        .ignoresSafeArea(.keyboard)
        .environment(layout)
        .environment(\.isCompact, layout.isCompact)
    }

    private var stage: some View {
        ZStack(alignment: .topLeading) {
            CelioColor.background
            HomeGround().layer(isShown: exchange.screen == .home, peek: min(1, pulled * 1.6))
            QuestionGround().layer(isShown: exchange.screen == .questions)
            NoteGround().layer(isShown: exchange.screen == .note)
            if layout.size != .zero {
                CardView(place: place, isPulling: isPulling, pulled: pulled, start: start)
                    .simultaneousGesture(pullDown, isEnabled: exchange.screen == .card)
            }
            SummaryGround().layer(isShown: exchange.screen == .answers)
            languageMenu
        }
        .coordinateSpace(.named("stage"))
        .contentShape(.rect)
        .simultaneousGesture(backSwipe)
        // Staff read the card as a full page, so the line at the bottom steps aside.
        .persistentSystemOverlays(exchange.screen == .card ? .hidden : .automatic)
        .accessibilityAction(.escape, back)
    }

    // MARK: Where the card is

    private var place: Place {
        let place = layout.place(on: exchange.screen)
        guard pull > 0, exchange.screen == .card else { return place }
        var pulled = place.toward(layout.place(on: .home), by: self.pulled)
        pulled.card.origin.y = pull * 0.62
        pulled.corner = 44 * min(1, pull / 60)
        return pulled
    }

    private var isPulling: Bool { exchange.isCardPulled }

    /// How far the card has been pulled toward home, from 0 to 1.
    private var pulled: CGFloat { min(1, pull / 460) }

    // MARK: The language button

    /// It stays put while the screens change under it.
    private var languageMenu: some View {
        LanguageMenu()
            .padding(.top, layout.top)
            .padding(.trailing, Metrics.edge)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .opacity(exchange.screen.hasLanguageMenu ? 1 - pulled * 2.5 : 0)
            .animation(exchange.screen.hasLanguageMenu ? .easeOut(duration: 0.2).delay(0.1) : .easeOut(duration: 0.13),
                       value: exchange.screen.hasLanguageMenu)
            .allowsHitTesting(exchange.screen.hasLanguageMenu)
            .accessibilityHidden(!exchange.screen.hasLanguageMenu)
    }

    // MARK: The two swipes every iPhone app has

    /// Down to close the card, with home waiting behind it.
    private var pullDown: some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { drag in
                let isDown = drag.translation.height > abs(drag.translation.width)
                guard isPulling || isDown else { return }
                exchange.isCardPulled = true
                pull = max(0, drag.translation.height - 10)
            }
            .onEnded { drag in
                guard isPulling else { return }
                exchange.isCardPulled = false
                if pull > 110 || drag.velocity.height > 500 { voice.stop(); exchange.open(.home) }
                pull = 0
            }
    }

    /// In from the left edge to go back.
    private var backSwipe: some Gesture {
        DragGesture(minimumDistance: 20)
            .onEnded { drag in
                guard drag.startLocation.x < 28, drag.translation.width > 70, abs(drag.translation.height) < 60 else { return }
                back()
            }
    }

    private func back() {
        voice.stop()
        switch exchange.screen {
        case .questions: exchange.back()
        case .answers: exchange.open(.questions) // their answers are still there
        case .card, .note: exchange.open(.home)
        case .opening, .welcome, .home: break
        }
    }
}

/// The one green card, with every screen's words on it.
private struct CardView: View {
    let place: Place
    let isPulling: Bool
    let pulled: CGFloat
    let start: () -> Void

    @Environment(Exchange.self) private var exchange
    @Environment(StageLayout.self) private var layout
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isLaid = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: [CelioColor.cardTop, CelioColor.cardBottom],
                           startPoint: UnitPoint(x: 0.4, y: 0), endPoint: UnitPoint(x: 0.6, y: 1))
            Color.white
                .opacity(exchange.isBright ? 1 : 0)
                .animation(.easeOut(duration: 0.35), value: exchange.isBright)
            PlateView(language: exchange.language, readsEveryRing: exchange.screen.readsEveryRing,
                      isLaid: isLaid, isOnWhite: exchange.isBright)
                .scaleEffect(place.radius / PlateView.radius)
                .position(place.plate)
                .animation(move(.plate), value: place)
            screens
                .transaction(value: place) { $0.animation = nil }
            PlateCenter(radius: layout.place(on: exchange.screen).radius, showsCode: showsCode)
                .geometryGroup()
                .position(place.plate)
                .animation(move(.plate), value: place)
        }
        .frame(width: place.card.width, height: place.card.height, alignment: .topLeading)
        .clipShape(.rect(cornerRadius: place.corner, style: .continuous))
        .background {
            RoundedRectangle(cornerRadius: place.corner, style: .continuous)
                .fill(CelioColor.cardBottom)
                .shadow(color: Color(red: 0.03, green: 0.165, blue: 0.14).opacity(0.3), radius: 6, y: 5)
        }
        .foregroundStyle(CelioColor.onCard)
        // The card moves as one piece. Without this, each word would take its own way to the new spot.
        .geometryGroup()
        .offset(x: place.card.minX, y: place.card.minY)
        .animation(move(.card), value: place)
        .onAppear { isLaid = true }
    }

    private func move(_ animation: Animation) -> Animation? {
        isPulling || reduceMotion ? nil : animation
    }

    private var showsCode: Bool {
        switch exchange.screen {
        case .home, .answers: true
        case .note: !layout.noteCoversPlate
        case .opening, .welcome, .card, .questions: false
        }
    }

    private var screens: some View {
        ZStack(alignment: .topLeading) {
            scene(.welcome) { WelcomeScene(start: start) }
            scene(.home) { HomeScene() }
            scene(.card) { CardScene().opacity(1 - pulled * 1.2) }
            scene(.questions) { QuestionScene() }
            scene(.answers) { SummaryScene() }
            scene(.note) { NoteScene() }
        }
    }

    /// Each screen's words are laid out at the size the card will be there, so nothing reflows on the way.
    private func scene(_ screen: Screen, @ViewBuilder content: () -> some View) -> some View {
        let size = layout.place(on: screen).card.size
        return content()
            .frame(width: size.width, height: size.height, alignment: .topLeading)
            .layer(isShown: exchange.screen == screen)
    }
}
