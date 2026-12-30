import SwiftUI

/// What staff read and hear. The words stay still and sit on a solid background.
struct CardScene: View {
    @Environment(Exchange.self) private var exchange
    @Environment(Voice.self) private var voice
    @Environment(StageLayout.self) private var layout
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundButton(label: "Close", symbol: "xmark") {
                voice.stop()
                exchange.open(.home)
            }
            .padding(.top, layout.top)
            .padding(.leading, Metrics.edge)

            words
                .padding(.top, layout.wordsTop)

            buttons
                .padding(.trailing, Metrics.edge)
                .padding(.bottom, layout.bottom)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        }
        .foregroundStyle(exchange.isBright ? CelioColor.brightInk : CelioColor.onCard)
        .animation(.easeOut(duration: 0.35), value: exchange.isBright)
    }

    /// Smaller type on a short phone or at large text sizes, and scrolling only when that isn't enough.
    private var words: some View {
        ViewThatFits(in: .vertical) {
            sizedWords(isSnug: false)
            sizedWords(isSnug: true)
            ScrollView { sizedWords(isSnug: true) }.scrollIndicators(.visible)
        }
        .frame(height: max(0, layout.roomForWords), alignment: .topLeading)
    }

    private func sizedWords(isSnug: Bool) -> some View {
        ZStack(alignment: .topLeading) {
            CardWords(language: exchange.language, isSnug: isSnug)
                .id(exchange.language)
                .transition(.words(reduceMotion: reduceMotion))
        }
        .measuresWords(on: .card, in: layout)
    }

    private var buttons: some View {
        VStack(spacing: 8) {
            Button { exchange.toggleBright() } label: {
                Label("Brighten", systemImage: "sun.max")
                    .labelStyle(TightLabelStyle())
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: height)
                    .contentShape(.capsule)
            }
            .buttonStyle(.plain)
            .floating(in: .capsule)
            .accessibilityAddTraits(exchange.isBright ? .isSelected : [])
            .accessibilityHint("Shows black words on white")
            .arrives(5)
            Button { voice.stop(); exchange.open(.questions) } label: {
                Text("Questions")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: height)
                    .foregroundStyle(exchange.isBright ? .white : CelioColor.onCardAction)
                    .background(exchange.isBright ? CelioColor.brightInk : CelioColor.cardAction, in: .capsule)
                    .contentShape(.capsule)
            }
            .buttonStyle(PressStyle())
            .arrives(6)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .frame(width: Metrics.sideButton)
    }

    private var height: CGFloat { layout.isCompact ? 48 : 56 }
}

private struct TightLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) { configuration.icon; configuration.title }
    }
}

private struct CardWords: View {
    let language: ExchangeLanguage
    let isSnug: Bool
    @Environment(Exchange.self) private var exchange
    @Environment(StageLayout.self) private var layout

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CardTag(leading: phrases.staffLabel, trailing: phrases.aiLabel)
                .foregroundStyle(exchange.isBright ? CelioColor.brightTag : CelioColor.sand)
                .arrives(0)
            Text(verbatim: phrases.title)
                .headline(layout.isCompact ? 44 : 52)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 8)
                .padding(.bottom, isSnug ? 8 : 16)
                .arrives(1.6)
            SpokenText(sentences: phrases.intro, first: 0, clip: .card, language: language, color: ink)
                .font(isSnug ? .headline : .title2.weight(.medium))
                .arrives(3.2)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(phrases.care.enumerated()), id: \.offset) { index, line in
                    SpokenText(sentences: [line], first: phrases.intro.count + index, clip: .card,
                               language: language, color: CelioColor.onSand)
                }
            }
            .font(isSnug ? .subheadline.weight(.medium) : .body.weight(.medium))
            .lineSpacing(isSnug ? 0 : 2)
            .padding(.vertical, isSnug ? 12 : 16)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .sand()
            .padding(.horizontal, Metrics.edge - Metrics.text)
            .padding(.vertical, isSnug ? 12 : 24)
            .arrives(4.8)
            SpokenText(sentences: [phrases.thanks], first: phrases.intro.count + phrases.care.count,
                       clip: .card, language: language, color: ink)
                .arrives(6)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Metrics.text)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var phrases: Phrases { language.phrases }
    private var ink: Color { exchange.isBright ? CelioColor.brightInk : CelioColor.onCard }
}

/// The small line above the words, such as "For staff" and "Translated with AI".
struct CardTag: View {
    let leading: String
    var trailing = ""

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                Text(verbatim: leading)
                Spacer(minLength: 12)
                Text(verbatim: trailing)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: leading)
                Text(verbatim: trailing)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .font(.subheadline.weight(.medium))
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }
}
