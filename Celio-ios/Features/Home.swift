import SwiftUI

/// The ivory side of home. The card in the middle belongs to the stage.
struct HomeGround: View {
    @Environment(Exchange.self) private var exchange
    @Environment(StageLayout.self) private var layout
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                CelioWordmark()
                Spacer()
                Text("Works offline").font(.subheadline).foregroundStyle(CelioColor.soft)
            }
            .frame(height: Metrics.nav)
            .padding(.horizontal, Metrics.text)

            ZStack(alignment: .leading) {
                Text(verbatim: exchange.phrases.greeting)
                    .headline(.serifItalic(layout.isCompact ? 44 : 52, relativeTo: .largeTitle))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .id(exchange.language)
                    .transition(.words(reduceMotion: reduceMotion))
                    .accessibilityAddTraits(.isHeader)
            }
            .padding(.horizontal, Metrics.text)
            .padding(.top, layout.gapUnderNav)
            .arrives(0)

            CardGap(screen: .home)
                .padding(.vertical, 16)
                .padding(.horizontal, Metrics.edge)

            VStack(spacing: 8) {
                Button("Present card") { exchange.open(.card) }
                    .buttonStyle(PillStyle())
                    .arrives(3)
                HStack(spacing: 8) {
                    Tile(title: "Card language", detail: Text(verbatim: exchange.language.nativeName), symbol: "character.bubble") {
                        exchange.isChoosingLanguage = true
                    }
                    .arrives(4)
                    Tile(title: "Share a note", detail: Text("Before you arrive"), symbol: "paperplane") {
                        exchange.open(.note)
                    }
                    .arrives(5)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Metrics.edge)
        }
        .padding(.top, layout.top)
        .padding(.bottom, layout.bottom)
        .foregroundStyle(CelioColor.ink)
    }
}

private struct Tile: View {
    let title: LocalizedStringKey
    let detail: Text
    let symbol: String
    let action: () -> Void
    @Environment(\.isCompact) private var isCompact

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                if !isCompact {
                    Image(systemName: symbol)
                        .font(.system(size: 21))
                        .symbolRenderingMode(.hierarchical)
                        .frame(height: 24)
                    Spacer(minLength: 12)
                }
                Text(title).font(.headline)
                detail.font(.subheadline).foregroundStyle(CelioColor.soft)
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 16)
            .padding(.vertical, isCompact ? 12 : 16)
            .frame(maxWidth: .infinity, minHeight: isCompact ? 64 : 108, maxHeight: .infinity, alignment: .leading)
            .paper()
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
    }
}

/// What the card says while it's on home. All of it is one button that opens the card.
struct HomeScene: View {
    @Environment(Exchange.self) private var exchange
    @Environment(StageLayout.self) private var layout

    var body: some View {
        Button { exchange.open(.card) } label: {
            VStack(alignment: .leading, spacing: 8) {
                Text(verbatim: english.title)
                    .headline(.serif(layout.isCompact ? 44 : 52, relativeTo: .largeTitle))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .arrives(1)
                Text(verbatim: english.intro.joined(separator: " "))
                    .foregroundStyle(CelioColor.onCardSoft)
                    .frame(maxWidth: 320, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .arrives(2)
            }
            .multilineTextAlignment(.leading)
            .padding(.top, 20)
            .padding(.horizontal, 16)
            .measuresWords(on: .home, in: layout)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens the card for staff")
    }

    private var english: Phrases { ExchangeLanguage.english.phrases }
}
