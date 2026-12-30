import SwiftUI

/// Sets the stage: what's remembered between launches, the opening, the language sheet,
/// and what the phone feels like in your hand.
struct ContentView: View {
    @AppStorage("hasCompletedWelcome") private var hasCompletedWelcome = false
    @AppStorage("exchangeLanguage") private var languageID = ExchangeLanguage.spanish.rawValue
    /// Changed in iPhone's own Settings app, under Celio.
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    @Bindable var exchange: Exchange
    @State private var voice: Voice
    @State private var wheel: Wheel
    @State private var message: LocalizedStringResource?

    init(exchange: Exchange) {
        self.exchange = exchange
        let voice = Voice()
        _voice = State(initialValue: voice)
        _wheel = State(initialValue: Wheel(voice: voice))
    }

    var body: some View {
        StageView(start: start)
            .overlay(alignment: .top) { Toast(message: message) }
            .sheet(isPresented: $exchange.isChoosingLanguage) { CardLanguageSheet() }
            .environment(exchange)
            .environment(voice)
            .environment(wheel)
            .tint(CelioColor.ink)
            .onTapGesture { finishOpening() }
            .task { await open() }
            .onChange(of: exchange.moment) { wheel.push(exchange.push) }
            .onChange(of: exchange.language) {
                wheel.language = exchange.language
                languageID = exchange.language.rawValue
            }
            .onChange(of: reduceMotion, initial: true) { wheel.staysStill = reduceMotion }
            .onChange(of: voice.isSpeaking) { if voice.isSpeaking { wheel.followVoice() } }
            .onChange(of: voice.failures) { show("Celio can’t play sound right now") }
            .onChange(of: exchange.copies) { show("Copied") }
            .onChange(of: scenePhase) { if scenePhase == .background { voice.stop() } }
            .modifier(Haptics(isOn: hapticsEnabled, voice: voice, exchange: exchange))
    }

    // MARK: Opening

    /// The rings are laid one by one, then the card moves on by itself. A tap skips the wait.
    private func open() async {
        guard exchange.screen == .opening else { return }
        if let language = ExchangeLanguage(rawValue: languageID) { exchange.speak(language) }
        wheel.language = exchange.language
        #if DEBUG
        if Rehearsal.begin(exchange, voice) { return }
        #endif
        try? await Task.sleep(for: .seconds(reduceMotion ? 0.4 : 1.25))
        finishOpening()
    }

    private func finishOpening() {
        guard exchange.screen == .opening else { return }
        exchange.open(hasCompletedWelcome ? .home : .welcome)
    }

    private func start() {
        hasCompletedWelcome = true
        exchange.open(.home)
    }

    private func show(_ message: LocalizedStringResource) {
        self.message = message
        Task {
            try? await Task.sleep(for: .seconds(1.9))
            if self.message == message { self.message = nil }
        }
    }
}

/// One feeling for each meaning: moving, choosing an answer, and something that worked.
private struct Haptics: ViewModifier {
    let isOn: Bool
    let voice: Voice
    let exchange: Exchange

    func body(content: Content) -> some View {
        content
            .sensoryFeedback(.selection, trigger: exchange.screen) { old, _ in isOn && old != .opening }
            .sensoryFeedback(.selection, trigger: exchange.language) { _, _ in isOn && exchange.screen != .opening }
            .sensoryFeedback(.impact(weight: .medium), trigger: exchange.answers) { _, new in isOn && !new.isEmpty }
            .sensoryFeedback(.impact(flexibility: .soft), trigger: voice.isSpeaking) { _, isSpeaking in isOn && isSpeaking }
            .sensoryFeedback(.success, trigger: exchange.copies) { _, _ in isOn }
    }
}

/// A short message under the camera, such as "Copied".
private struct Toast: View {
    let message: LocalizedStringResource?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if let message {
                Text(message)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(.black, in: .capsule)
                    .transition(reduceMotion ? .opacity : .scale(scale: 0.7, anchor: .top).combined(with: .opacity))
            }
        }
        .padding(.top, 4)
        .animation(.arrive, value: message != nil)
        .allowsHitTesting(false)
        .onChange(of: message != nil) {
            if let message { AccessibilityNotification.Announcement(String(localized: message)).post() }
        }
    }
}

#Preview {
    ContentView(exchange: Exchange())
}
