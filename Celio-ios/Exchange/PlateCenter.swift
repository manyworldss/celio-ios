import SwiftUI

/// What's in the middle of the plate: the logo, the language you picked, or the play button.
struct PlateCenter: View {
    let radius: CGFloat
    let showsCode: Bool
    @Environment(Exchange.self) private var exchange
    @Environment(StageLayout.self) private var layout

    var body: some View {
        ZStack {
            CelioWordmark(size: 28)
                .shown(exchange.screen.readsEveryRing)
            Text(verbatim: exchange.language.code)
                .font(.custom("InstrumentSerif-Regular", fixedSize: min(layout.isCompact ? 44 : 52, radius * 0.42)))
                .shown(showsCode)
            PlayButton(size: exchange.screen == .questions ? (layout.isCompact ? 56 : 64) : (layout.isCompact ? 68 : 80))
                .shown(exchange.screen == .card || exchange.screen == .questions, from: 0.4)
        }
        .foregroundStyle(Color("plateInk"))
    }
}

private extension View {
    func shown(_ isShown: Bool, from scale: CGFloat = 1) -> some View {
        self.opacity(isShown ? 1 : 0)
            .scaleEffect(isShown ? 1 : scale)
            .animation(isShown ? .arrive.delay(0.15) : .easeOut(duration: 0.15), value: isShown)
            .allowsHitTesting(isShown)
            .accessibilityHidden(!isShown)
    }
}

/// Celio only speaks when this is pressed.
struct PlayButton: View {
    let size: CGFloat
    @Environment(Exchange.self) private var exchange
    @Environment(Voice.self) private var voice
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button {
            voice.toggle(exchange.screen == .questions ? .question(exchange.question) : .card, in: exchange.language)
        } label: {
            Image(systemName: voice.isSpeaking ? "stop.fill" : "play.fill")
                .contentTransition(.symbolEffect(.replace))
                .font(.system(size: size * 0.34))
                .offset(x: voice.isSpeaking ? 0 : size * 0.03)
                .frame(width: size, height: size)
                .foregroundStyle(CelioColor.onPlay)
                .background {
                    Circle()
                        .fill(LinearGradient(colors: [CelioColor.playTop, CelioColor.playBottom],
                                             startPoint: UnitPoint(x: 0.3, y: 0), endPoint: UnitPoint(x: 0.7, y: 1))
                            .shadow(.inner(color: .white.opacity(0.3), radius: 0.5, y: 1)))
                        .shadow(color: Color(red: 0.03, green: 0.165, blue: 0.14).opacity(0.45), radius: 9, y: 9)
                }
                .overlay { arc }
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .scaleEffect(reduceMotion ? 1 : 1 + voice.loudness * 0.07)
        .animation(.linear(duration: 0.12), value: voice.loudness)
        .animation(.arrive, value: size)
        .accessibilityLabel(voice.isSpeaking ? "Stop" : "Listen")
        .accessibilityHint(voice.isSpeaking ? "" : "Reads this out loud in \(exchange.language.englishName)")
        .accessibilityAddTraits(.startsMediaSession)
    }

    private var arc: some View {
        Circle()
            .trim(from: 0, to: voice.progress)
            .stroke(CelioColor.playArc, style: StrokeStyle(lineWidth: size * 0.05, lineCap: .round))
            .rotationEffect(.degrees(-90))
            .padding(-size * 0.06)
            .opacity(voice.isSpeaking ? 1 : 0)
            .animation(.linear(duration: 0.05), value: voice.progress)
    }
}
