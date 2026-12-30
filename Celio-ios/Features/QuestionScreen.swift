import SwiftUI

/// The question on the card. Celio reads it out, and staff answer out loud.
struct QuestionScene: View {
    @Environment(Exchange.self) private var exchange
    @Environment(StageLayout.self) private var layout
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .topLeading) {
            ZStack(alignment: .topLeading) {
                question
                    .id(turn)
                    .transition(.turn(exchange.direction, reduceMotion: reduceMotion))
            }
            .arrives(0)
            ZStack(alignment: .bottomLeading) {
                underline
                    .id(exchange.answer.map { "\(turn)\($0)" } ?? turn)
                    .transition(.words(reduceMotion: reduceMotion))
            }
            .frame(width: underlineWidth, alignment: .leading)
            .padding(.leading, 16)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            .arrives(1)
        }
    }

    private var turn: String { "\(exchange.language)\(exchange.question)" }

    /// Long questions step down in size until the plate has its room.
    private var question: some View {
        ViewThatFits(in: .vertical) {
            sized(layout.isCompact ? 36 : 44)
            sized(32)
            sized(28)
            sized(25).minimumScaleFactor(0.5)
        }
        .frame(height: layout.roomForQuestion, alignment: .topLeading)
    }

    private func sized(_ size: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            CardTag(leading: exchange.phrases.count(exchange.question.rawValue), trailing: exchange.phrases.answerAloud)
                .foregroundStyle(CelioColor.sand)
            SpokenText(sentences: [exchange.phrases.questions[exchange.question.rawValue]], first: 0,
                       clip: .question(exchange.question), language: exchange.language, color: CelioColor.onCard)
                .font(.serif(size))
                .tracking(-0.5)
                .lineHeight(.multiple(factor: 1.02))
                .accessibilityAddTraits(.isHeader)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 20)
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .measuresWords(on: .questions, in: layout)
    }

    /// The question in English. Once there's an answer, what that answer means.
    private var underline: some View {
        Text(verbatim: exchange.answer.flatMap(exchange.question.statement)
             ?? (exchange.language == .english ? "" : exchange.question.english))
            .font(.subheadline)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var underlineWidth: CGFloat {
        let place = layout.place(on: .questions)
        return max(100, place.plate.x - place.radius - 24)
    }
}

/// You tap what you hear, so staff never have to touch the phone.
struct QuestionGround: View {
    @Environment(Exchange.self) private var exchange
    @Environment(Voice.self) private var voice
    @Environment(StageLayout.self) private var layout

    var body: some View {
        VStack(spacing: 0) {
            RoundButton(label: "Back", symbol: "chevron.left") {
                voice.stop()
                exchange.back()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            CardGap(screen: .questions)
                .padding(.top, layout.gapUnderNav)
                .padding(.bottom, 16)
            VStack(spacing: 8) {
                ForEach(Answer.allCases) { answer in
                    AnswerRow(answer: answer).arrives(2 + Double(answer.rawValue))
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel("What they answered")
            foot
                .padding(.top, 16)
                .arrives(5)
        }
        .padding(.top, layout.top)
        .padding(.bottom, layout.bottom)
        .padding(.horizontal, Metrics.edge)
        .foregroundStyle(CelioColor.ink)
    }

    private var foot: some View {
        let hasAnswer = exchange.answer != nil
        return ZStack {
            Text("Tap what you hear.")
                .foregroundStyle(CelioColor.soft)
                .opacity(hasAnswer ? 0 : 1)
                .accessibilityHidden(hasAnswer)
            Button(exchange.isLastStep ? "See what they told you" : "Next question") {
                voice.stop()
                exchange.next()
            }
            .buttonStyle(PillStyle())
            .opacity(hasAnswer ? 1 : 0)
            .offset(y: hasAnswer ? 0 : 8)
            .allowsHitTesting(hasAnswer)
            .accessibilityHidden(!hasAnswer)
        }
        .animation(hasAnswer ? .arrive.delay(0.1) : .easeOut(duration: 0.16), value: hasAnswer)
    }
}

private struct AnswerRow: View {
    let answer: Answer
    @Environment(Exchange.self) private var exchange
    @Environment(Voice.self) private var voice
    @Environment(StageLayout.self) private var layout
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The color spreads from where the finger landed.
    @State private var touch = CGPoint(x: 180, y: 32)

    var body: some View {
        Button {
            voice.stop()
            exchange.say(answer)
        } label: {
            HStack {
                Text(verbatim: exchange.phrases.answers[answer.rawValue])
                    .font(.serif(layout.isCompact ? 28 : 34))
                    .lineHeight(.multiple(factor: 1))
                Spacer(minLength: 12)
                if exchange.language != .english { Text(verbatim: answer.english) }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(ink)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: layout.isCompact ? 56 : 64)
            .background { fill.clipShape(.rect(cornerRadius: Metrics.itemCorner, style: .continuous)) }
            .background { paper }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .simultaneousGesture(DragGesture(minimumDistance: 0).onChanged { touch = $0.startLocation })
        .scaleEffect(isBeingRead && !reduceMotion ? 1.03 : 1)
        .animation(.arrive, value: isBeingRead)
        .accessibilityLabel(Text(verbatim: answer.english))
        .accessibilityAddTraits(isPicked ? .isSelected : [])
    }

    /// The two answers that weren't picked lie flat on the background.
    private var paper: some View {
        RoundedRectangle(cornerRadius: Metrics.itemCorner, style: .continuous)
            .fill((isBeingRead ? CelioColor.heard : CelioColor.paper).lifted)
            .opacity(exchange.answer == nil || isPicked ? 1 : 0)
            .animation(.easeOut(duration: 0.3), value: exchange.answer)
    }

    private var fill: some View {
        GeometryReader { proxy in
            Circle()
                .fill(answer == .unsure ? CelioColor.sand : CelioColor.picked)
                .frame(width: proxy.size.width * 2.2, height: proxy.size.width * 2.2)
                .scaleEffect(isPicked || reduceMotion ? 1 : 0.001)
                .position(touch)
                .opacity(isPicked ? 1 : 0)
                .animation(isPicked ? .arrive : .easeOut(duration: 0.2), value: isPicked)
        }
    }

    private var isPicked: Bool { exchange.answer == answer }

    /// The voice is saying this answer right now.
    private var isBeingRead: Bool {
        guard voice.clip == .question(exchange.question), let answers = voice.said.last else { return false }
        return answers - 1 == answer.rawValue
    }

    private var ink: Color {
        guard let picked = exchange.answer else { return CelioColor.ink }
        guard picked == answer else { return CelioColor.soft }
        return answer == .unsure ? CelioColor.onSand : CelioColor.onPicked
    }
}
