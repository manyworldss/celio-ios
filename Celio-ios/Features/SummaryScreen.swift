import SwiftUI

struct SummaryScene: View {
    @Environment(StageLayout.self) private var layout

    var body: some View {
        Text("What they\ntold you")
            .headline(layout.isCompact ? 44 : 52)
            .lineLimit(2)
            .minimumScaleFactor(0.5)
            .accessibilityAddTraits(.isHeader)
            .frame(width: roomBesidePlate, alignment: .leading)
            .padding(.top, Metrics.hidden + layout.top + layout.gapUnderNav)
            .padding(.leading, Metrics.text)
            .arrives(0)
            .measuresWords(on: .answers, in: layout)
    }

    private var roomBesidePlate: CGFloat {
        let place = layout.place(on: .answers)
        return max(100, place.plate.x - place.radius - 8 - Metrics.text)
    }
}

/// Their answers, as plain statements. Tapping one goes back to that question.
struct SummaryGround: View {
    @Environment(Exchange.self) private var exchange
    @Environment(StageLayout.self) private var layout
    /// At large text sizes the answers don't all fit, so they scroll.
    @State private var scrolls = false

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: max(0, (layout.words[.answers] ?? 0) - Metrics.hidden + 32))
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(Question.allCases) { question in
                        Slip(question: question)
                            .arrives(1.5 + Double(question.rawValue) * 2, from: 60)
                    }
                }
                .padding(.horizontal, Metrics.edge)
            }
            .scrollBounceBehavior(.basedOnSize)
            .onScrollGeometryChange(for: Bool.self) { $0.contentSize.height > $0.containerSize.height + 1 } action: { scrolls = $1 }
            .scrollClipDisabled(!scrolls)
            .padding(.horizontal, -Metrics.edge)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("stage")) } action: { layout.leaveGap($0, on: .answers) }
            Text("Celio can’t tell you if a meal is safe. It only shows what they told you.")
                .font(.subheadline)
                .foregroundStyle(CelioColor.soft)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .arrives(5)
            Button("Done") { exchange.open(.home) }
                .buttonStyle(PillStyle())
                .arrives(6)
        }
        .padding(.horizontal, Metrics.edge)
        .padding(.bottom, layout.bottom)
        .foregroundStyle(CelioColor.ink)
    }
}

private struct Slip: View {
    let question: Question
    @Environment(Exchange.self) private var exchange

    var body: some View {
        let answer = exchange.answers[question] ?? .unsure
        Button { exchange.revisit(question) } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: (question.statement(for: answer) ?? question.english).settled)
                    .headline(28, spacing: 1.12, relativeTo: .title)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                if answer == .unsure {
                    HStack {
                        Text("They weren’t sure")
                        Spacer()
                        Text("Ask again").fontWeight(.semibold).underline()
                    }
                } else {
                    Text("They said “\(exchange.phrases.answers[answer.rawValue])”").foregroundStyle(CelioColor.soft)
                }
            }
            .font(.subheadline)
            .foregroundStyle(answer == .unsure ? CelioColor.onSand : CelioColor.ink)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .modifier(SlipFill(isUnsure: answer == .unsure))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityHint("Goes back to this question")
    }
}

private struct SlipFill: ViewModifier {
    let isUnsure: Bool

    func body(content: Content) -> some View {
        if isUnsure { content.sand() } else { content.paper() }
    }
}
