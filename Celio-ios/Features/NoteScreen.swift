import SwiftUI

/// The note you send before you get there.
struct NoteScene: View {
    @Environment(Exchange.self) private var exchange
    @Environment(StageLayout.self) private var layout
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ViewThatFits(in: .vertical) {
            sized(.body)
            sized(.subheadline)
            sized(.footnote)
            ScrollView { sized(.footnote) }
        }
        .frame(height: max(0, layout.place(on: .note).card.height - 24), alignment: .topLeading)
    }

    private func sized(_ font: Font) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            CardTag(leading: exchange.isReadingNoteInEnglish ? "In English" : exchange.language.nativeName)
                .foregroundStyle(CelioColor.sand)
            ZStack(alignment: .topLeading) {
                Text(verbatim: exchange.shownNote.settled)
                    .font(font)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
                    .environment(\.locale, Locale(identifier: exchange.noteLanguage.rawValue))
                    .id("\(exchange.noteLanguage)\(exchange.recipient)")
                    .transition(.words(reduceMotion: reduceMotion))
            }
        }
        .padding(.top, 20)
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .measuresWords(on: .note, in: layout)
        .arrives(4)
    }
}

struct NoteGround: View {
    @Environment(Exchange.self) private var exchange
    @Environment(StageLayout.self) private var layout
    @FocusState private var isNaming: Bool

    var body: some View {
        @Bindable var exchange = exchange
        VStack(alignment: .leading, spacing: 0) {
            RoundButton(label: "Back", symbol: "chevron.left") { exchange.open(.home) }
                .padding(.leading, Metrics.edge)
            Text("Who’s it for?")
                .headline(layout.isCompact ? 44 : 52)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, layout.gapUnderNav)
                .padding(.horizontal, Metrics.text)
                .arrives(0)
            Picker("Who’s it for?", selection: Binding(get: { exchange.recipient }, set: exchange.write)) {
                ForEach(Recipient.allCases) { Text($0.name).tag($0) }
            }
            .pickerStyle(.segmented)
            .controlSize(.large)
            .padding(.top, spacing)
            .padding(.horizontal, Metrics.edge)
            .arrives(1)
            nameRow
                .padding(.top, spacing)
                .padding(.horizontal, Metrics.text)
                .arrives(2)
            languageRow
                .padding(.top, spacing)
                .padding(.horizontal, Metrics.text)
                .arrives(3)
            CardGap(screen: .note)
                .padding(.top, 8)
                .padding(.bottom, 16)
                .padding(.horizontal, Metrics.edge)
            footer
                .padding(.horizontal, Metrics.edge)
                .arrives(5)
        }
        .padding(.top, layout.top)
        .padding(.bottom, layout.bottom)
        .foregroundStyle(CelioColor.ink)
        // The note itself keeps growing. The controls around it stop here to leave it room.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .onChange(of: exchange.includesName) { _, isOn in isNaming = isOn && exchange.name.isEmpty }
        .onChange(of: exchange.screen) { isNaming = false }
    }

    private var spacing: CGFloat { layout.isCompact ? 12 : 16 }

    private var nameRow: some View {
        @Bindable var exchange = exchange
        return HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text("Include my name").font(.headline)
                if exchange.includesName {
                    TextField("Your name", text: $exchange.name)
                        .focused($isNaming)
                        .submitLabel(.done)
                        .textContentType(.givenName)
                        .autocorrectionDisabled()
                } else {
                    Text("Off by default").foregroundStyle(CelioColor.soft)
                }
            }
            .font(.subheadline)
            Spacer()
            Toggle("Include my name", isOn: $exchange.includesName)
                .labelsHidden()
                .tint(CelioColor.cardTop)
        }
    }

    private var languageRow: some View {
        HStack {
            Text(exchange.isReadingNoteInEnglish ? "Just for you" : "What they’ll get").foregroundStyle(CelioColor.soft)
            Spacer()
            if exchange.language != .english {
                Button(exchange.isReadingNoteInEnglish ? "Back to \(exchange.language.nativeName)" : "Read in English") {
                    exchange.toggleEnglishNote()
                }
                .fontWeight(.semibold)
                .buttonStyle(PressStyle())
                .contentShape(.rect.inset(by: -12))
            }
        }
        .font(.subheadline)
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(verbatim: exchange.recipient.reminder)
                .font(.subheadline)
                .foregroundStyle(CelioColor.soft)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 16)
            HStack(spacing: 8) {
                ShareLink(item: exchange.note) { Text("Share note") }
                    .buttonStyle(PillStyle())
                    .containerRelativeFrame(.horizontal) { width, _ in (width - Metrics.edge * 2 - 8) * 0.6 }
                Button("Copy", action: exchange.copyNote)
                .buttonStyle(PillStyle(kind: .paper))
            }
        }
    }
}
