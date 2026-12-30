import SwiftUI

/// Light is ivory and green. Dark is near-black with one teal for whatever you press.
enum CelioColor {
    static let background = Color("background")
    static let ink = Color("ink")
    static let soft = Color("soft")
    static let paper = Color("paper")
    static let sunk = Color("sunk")
    static let action = Color("action")
    static let onAction = Color("onAction")
    static let heard = Color("heard")
    static let picked = Color("picked")
    static let onPicked = Color("onPicked")

    static let cardTop = Color("cardTop")
    static let cardBottom = Color("cardBottom")
    static let onCard = Color("onCard")
    static let onCardSoft = Color("onCardSoft")
    static let cardAction = Color("cardAction")
    static let onCardAction = Color("onCardAction")
    static let sand = Color("sand")
    static let onSand = Color("onSand")
    static let playTop = Color("playTop")
    static let playBottom = Color("playBottom")
    static let onPlay = Color("onPlay")
    static let playArc = Color("playArc")

    /// Brighten is the same in light and dark: black on white.
    static let brightInk = Color(white: 0.067)
    static let brightButton = Color(red: 0.945, green: 0.937, blue: 0.918)
    static let brightTag = Color(red: 0.42, green: 0.267, blue: 0.075)
}

/// In light, a soft shadow lifts a shape off the ivory. In dark, a thin light along its top edge does.
struct Lifted<S: InsettableShape>: View {
    let color: Color
    let shape: S

    var body: some View {
        shape.fill(color)
            .shadow(color: Color("lift"), radius: 1, y: 1)
            .shadow(color: Color("lift"), radius: 5, y: 4)
            .overlay { shape.strokeBorder(LinearGradient(colors: [Color("glint"), .clear], startPoint: .top, endPoint: .center)) }
    }
}

nonisolated enum Metrics {
    /// Two left edges on every screen: 16 for shapes, 32 for text.
    static let edge: CGFloat = 16
    static let text: CGFloat = 32
    static let nav: CGFloat = 44
    static let cardCorner: CGFloat = 36
    static let itemCorner: CGFloat = 24
    static let sideButton: CGFloat = 128
    /// How much of the card is above the top of the screen on the summary.
    static let hidden: CGFloat = 40
}

extension Font {
    static func wordmark(_ size: CGFloat) -> Font { .custom("Poppins-SemiBold", fixedSize: size) }
}

/// The big serif lines. They sit close together, and the extra room the font keeps above
/// its letters is taken out so they line up with the shapes around them.
private struct Headline: ViewModifier {
    let isItalic: Bool
    let spacing: CGFloat
    @ScaledMetric private var size: CGFloat

    init(size: CGFloat, isItalic: Bool, spacing: CGFloat, style: Font.TextStyle) {
        self.isItalic = isItalic
        self.spacing = spacing
        _size = ScaledMetric(wrappedValue: size, relativeTo: style)
    }

    func body(content: Content) -> some View {
        content
            .font(.custom(isItalic ? "InstrumentSerif-Italic" : "InstrumentSerif-Regular", fixedSize: size))
            .tracking(-size * 0.012)
            .lineHeight(.multiple(factor: spacing))
            .offset(y: -size * 0.15)
    }
}

extension View {
    func headline(_ size: CGFloat, isItalic: Bool = false, spacing: CGFloat = 1.02,
                  relativeTo style: Font.TextStyle = .largeTitle) -> some View {
        modifier(Headline(size: size, isItalic: isItalic, spacing: spacing, style: style))
    }
}

/// How things move. The plate lands a breath after the card it sits on.
extension Animation {
    static let card = Animation.spring(response: 0.405, dampingFraction: 1)
    static let plate = Animation.spring(response: 0.483, dampingFraction: 0.84)
    static let arrive = Animation.timingCurve(0.32, 0.72, 0, 1, duration: 0.52)
}

/// Every button gives a little under a finger.
struct PressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .opacity(configuration.isPressed && reduceMotion ? 0.8 : 1)
            .animation(.timingCurve(0.32, 0.72, 0, 1, duration: 0.2), value: configuration.isPressed)
    }
}

/// The wide rounded buttons.
struct PillStyle: ButtonStyle {
    enum Kind { case action, card, paper }

    var kind = Kind.action
    @Environment(\.isCompact) private var isCompact

    func makeBody(configuration: Configuration) -> some View {
        PressStyle().makeBody(configuration: configuration)
            .font(.headline)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: isCompact ? 52 : 56)
            .foregroundStyle(ink)
            .background { Lifted(color: fill, shape: Capsule()) }
            .contentShape(.capsule)
    }

    private var fill: Color {
        switch kind {
        case .action: CelioColor.action
        case .card: CelioColor.cardAction
        case .paper: CelioColor.paper
        }
    }

    private var ink: Color {
        switch kind {
        case .action: CelioColor.onAction
        case .card: CelioColor.onCardAction
        case .paper: CelioColor.ink
        }
    }
}

extension View {
    /// The ivory pieces that sit on the background: tiles, answers, and slips.
    func paper(corner: CGFloat = Metrics.itemCorner) -> some View {
        background { Lifted(color: CelioColor.paper, shape: RoundedRectangle(cornerRadius: corner, style: .continuous)) }
    }

    /// The sand box, for what matters most. It lies flat.
    func sand() -> some View {
        background(CelioColor.sand, in: .rect(cornerRadius: Metrics.itemCorner, style: .continuous))
    }

    /// Controls that float above a screen, in iPhone's own glass.
    func floating(in shape: some Shape) -> some View { modifier(Floating(shape: shape)) }
}

/// Glass takes its light or dark look from the phone, but the card is green in both and Brighten
/// is white in both, so the glass follows what's behind it.
private struct Floating<S: Shape>: ViewModifier {
    let shape: S
    @Environment(Exchange.self) private var exchange
    @Environment(\.colorScheme) private var phone

    func body(content: Content) -> some View {
        content
            .glassEffect(.regular.tint(isOnCard ? nil : CelioColor.paper.opacity(0.8)).interactive(), in: shape)
            .environment(\.colorScheme, !isOnCard ? phone : exchange.isBright ? .light : .dark)
    }

    private var isOnCard: Bool { exchange.screen == .card }
}

/// The back and close buttons.
struct RoundButton: View {
    let label: LocalizedStringKey
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .semibold))
                .frame(width: Metrics.nav, height: Metrics.nav)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .floating(in: .circle)
        .accessibilityLabel(Text(label))
    }
}

struct CelioMark: View {
    let size: CGFloat

    var body: some View {
        Canvas { context, area in
            context.scaleBy(x: area.width / 100, y: area.height / 100)
            let teal = Gradient(colors: [Color(red: 0.141, green: 0.651, blue: 0.608), Color(red: 0.271, green: 0.808, blue: 0.765)])
            context.fill(Path(ellipseIn: CGRect(x: 14, y: 20, width: 68, height: 68)),
                         with: .linearGradient(teal, startPoint: CGPoint(x: 14, y: 88), endPoint: CGPoint(x: 82, y: 20)))
            var short = Path()
            short.move(to: CGPoint(x: 32.5, y: 50.5))
            short.addLine(to: CGPoint(x: 45, y: 63))
            context.stroke(short, with: .color(.white), style: StrokeStyle(lineWidth: 10, lineCap: .round))
            var long = Path()
            long.move(to: CGPoint(x: 41.2, y: 59.7))
            long.addLine(to: CGPoint(x: 86.5, y: 12.7))
            long.addLine(to: CGPoint(x: 89.5, y: 15.3))
            long.addLine(to: CGPoint(x: 48.8, y: 66.3))
            long.closeSubpath()
            context.fill(long, with: .color(.white))
            context.fill(Path(ellipseIn: CGRect(x: 40, y: 58, width: 10, height: 10)), with: .color(.white))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

struct CelioWordmark: View {
    var size: CGFloat = 22

    var body: some View {
        HStack(spacing: size * 0.18) {
            CelioMark(size: size * 1.5)
            Text(verbatim: "Celio").font(.wordmark(size)).tracking(-size * 0.02)
        }
        .padding(.leading, -size * 0.2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Celio")
    }
}
