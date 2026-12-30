import SwiftUI

/// The button in the corner: iPhone's own menu, with every language in its own name.
struct LanguageMenu: View {
    @Environment(Exchange.self) private var exchange
    @Environment(Voice.self) private var voice

    var body: some View {
        Menu {
            Picker("Card language", selection: Binding(get: { exchange.language }, set: speak)) {
                ForEach(ExchangeLanguage.allCases) { Text(verbatim: $0.nativeName).tag($0) }
            }
            .pickerStyle(.inline)
        } label: {
            HStack(spacing: 6) {
                Text(verbatim: exchange.language.nativeName).fontWeight(.semibold)
                Image(systemName: "chevron.down").font(.system(size: 12, weight: .bold)).opacity(0.75)
            }
            .foregroundStyle(ink)
            .padding(.leading, 16)
            .padding(.trailing, 14)
            .frame(height: Metrics.nav)
            .contentShape(.capsule)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .menuStyle(.button)
        .buttonStyle(.plain)
        .floating(in: .capsule)
        .accessibilityLabel("Card language")
        .accessibilityValue(exchange.language.englishName)
    }

    private var ink: Color {
        guard exchange.screen == .card else { return CelioColor.ink }
        return exchange.isBright ? CelioColor.brightInk : CelioColor.onCard
    }

    private func speak(_ language: ExchangeLanguage) {
        voice.stop()
        exchange.speak(language)
    }
}

/// The sheet that opens from home.
struct CardLanguageSheet: View {
    @Environment(Exchange.self) private var exchange
    @Environment(\.dismiss) private var dismiss
    @State private var height: CGFloat = 480

    var body: some View {
        VStack(spacing: 16) {
            Text("Card language")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 28)
            VStack(spacing: 0) {
                ForEach(ExchangeLanguage.allCases) { language in
                    if language != .english { Divider().padding(.leading, 16) }
                    row(language)
                }
            }
            .paper(corner: 30)
            Text("The voice and translations are made with AI.")
                .font(.subheadline)
                .foregroundStyle(CelioColor.soft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 8)
        }
        .padding(.horizontal, 16)
        .foregroundStyle(CelioColor.ink)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .presentationBackground(CelioColor.background)
    }

    private func row(_ language: ExchangeLanguage) -> some View {
        let isPicked = language == exchange.language
        return Button {
            exchange.speak(language)
            dismiss()
        } label: {
            HStack(spacing: 12) {
                Text(verbatim: language.nativeName).headline(30, spacing: 1, relativeTo: .title)
                Spacer()
                if language != .english {
                    Text(verbatim: language.englishName).foregroundStyle(CelioColor.soft)
                }
                Image(systemName: "checkmark")
                    .fontWeight(.semibold)
                    .opacity(isPicked ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 60)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(Text(verbatim: language.englishName))
        .accessibilityAddTraits(isPicked ? .isSelected : [])
    }
}
