import SwiftUI
import UIKit

/// The plate: five rings, one per language, each reading "yes, no, I don't know".
/// It's always drawn at one size and scaled into place, so moving it is cheap.
struct PlateView: View {
    static let radius: CGFloat = 185
    /// The design was drawn on a plate with a radius of 480.
    static let scale = radius / 480

    let language: ExchangeLanguage
    let readsEveryRing: Bool
    let isLaid: Bool
    let isOnWhite: Bool

    @Environment(Wheel.self) private var wheel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            PlateShadow(isOnWhite: false).opacity(isOnWhite ? 0 : 1)
            PlateShadow(isOnWhite: true).opacity(isOnWhite ? 1 : 0)
            dish
            ForEach(Array(ExchangeLanguage.allCases.enumerated()), id: \.element) { ring, language in
                lettering(ring, language)
            }
        }
        .frame(width: Self.radius * 2, height: Self.radius * 2)
        .animation(.easeOut(duration: 0.35), value: isOnWhite)
        .accessibilityHidden(true)
    }

    private var dish: some View {
        Circle()
            .fill(RadialGradient(stops: [
                .init(color: Color("plateInner"), location: 0),
                .init(color: Color("plateInner"), location: 0.566),
                .init(color: Color("plateRise"), location: 0.665),
                .init(color: Color("plateEdge"), location: 1)
            ], center: .center, startRadius: 0, endRadius: Self.radius))
            .overlay {
                Circle().fill(LinearGradient(stops: shine, startPoint: UnitPoint(x: 0.1, y: -0.07), endPoint: UnitPoint(x: 0.9, y: 1.07)))
            }
            .overlay { well }
            .frame(width: Self.radius * 2, height: Self.radius * 2)
    }

    private var isDark: Bool { colorScheme == .dark }

    private var shine: [Gradient.Stop] {
        let shade = isDark ? Color.black : Color(red: 0.47, green: 0.39, blue: 0.26)
        return [
            .init(color: .white.opacity(isDark ? 0.13 : 0.75), location: 0),
            .init(color: .white.opacity(0), location: 0.37),
            .init(color: shade.opacity(0), location: 0.6),
            .init(color: shade.opacity(isDark ? 0.4 : 0.2), location: 1)
        ]
    }

    private var well: some View {
        let shade = isDark ? Color.black.opacity(0.6) : Color(red: 0.43, green: 0.36, blue: 0.24).opacity(0.28)
        return Circle()
            .fill(LinearGradient(colors: [Color("wellTop"), Color("wellBottom")], startPoint: .topLeading, endPoint: .bottomTrailing)
                .shadow(.inner(color: shade, radius: 5, y: 5.4))
                .shadow(.inner(color: .white.opacity(isDark ? 0.07 : 1), radius: 1.5, y: -1.4)))
            .overlay { Circle().stroke(.white.opacity(isDark ? 0.05 : 0.9), lineWidth: 1.2) }
            .frame(width: Self.radius * 0.82, height: Self.radius * 0.82)
    }

    private func lettering(_ ring: Int, _ language: ExchangeLanguage) -> some View {
        let isLit = language == self.language && !readsEveryRing
        let quiet = isDark ? 0.3 : 0.26
        let read = isDark ? 0.86 : 0.82
        return Image(uiImage: RingLettering.image(for: language))
            .renderingMode(.template)
            .interpolation(.high)
            .foregroundStyle(Color(isLit ? "plateLamp" : "plateInk"))
            .opacity(isLaid ? (isLit ? 1 : readsEveryRing ? read : quiet) : 0)
            .animation(.easeOut(duration: 0.4), value: isLit)
            .animation(.easeOut(duration: 0.4), value: readsEveryRing)
            // Laid from the middle out when the app opens.
            .animation(reduceMotion ? nil : .easeOut(duration: 0.4).delay(Double(5 - ring) * 0.11), value: isLaid)
            .rotationEffect(.degrees(wheel.angles[ring]))
    }
}

/// Two soft shadows, drawn as gradients because a real blur would be redone on every frame.
private struct PlateShadow: View {
    let isOnWhite: Bool

    var body: some View {
        let color = isOnWhite ? Color(red: 0.07, green: 0.21, blue: 0.185) : Color(red: 0.012, green: 0.094, blue: 0.078)
        ZStack {
            if isOnWhite {
                soft(color, strength: 0.34, edge: 480, spread: 35, drop: 6)
                soft(color, strength: 0.34, edge: 470, spread: 45, drop: 50)
                Circle().stroke(color.opacity(0.16), lineWidth: 1.5)
                    .frame(width: PlateView.radius * 2, height: PlateView.radius * 2)
            } else {
                soft(color, strength: 0.55, edge: 470, spread: 45, drop: 60)
                soft(color, strength: 0.3, edge: 480, spread: 12, drop: 14)
            }
        }
    }

    /// The falloff of a blurred disc.
    private func soft(_ color: Color, strength: Double, edge: Double, spread: Double, drop: CGFloat) -> some View {
        let reach = edge + spread * 3
        let stops = (0...16).map { step in
            let distance = edge - spread * 3 + spread * 6 * Double(step) / 16
            return Gradient.Stop(color: color.opacity(strength * 0.5 * erfc((distance - edge) / (spread * 1.414))),
                                 location: distance / reach)
        }
        let radius = reach * PlateView.scale
        return Circle()
            .fill(RadialGradient(stops: stops, center: .center, startRadius: 0, endRadius: radius))
            .frame(width: radius * 2, height: radius * 2)
            .offset(y: drop * PlateView.scale)
    }
}

/// The words on each ring, drawn once as a picture that can then be turned and colored.
private enum RingLettering {
    private static var drawn: [ExchangeLanguage: UIImage] = [:]

    static func image(for language: ExchangeLanguage) -> UIImage {
        if let image = drawn[language] { return image }
        let image = draw(language)
        drawn[language] = image
        return image
    }

    private static func draw(_ language: ExchangeLanguage) -> UIImage {
        let ring = CGFloat(ExchangeLanguage.allCases.firstIndex(of: language) ?? 0)
        let radius = (446 - ring * 52) * PlateView.scale
        let side = (radius + 30 * PlateView.scale) * 2
        let size = 50 * PlateView.scale
        let font = UIFont(name: "InstrumentSerif-Regular", size: size) ?? .systemFont(ofSize: size)
        let style: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: UIColor.black]
        let letters = language.phrases.answers.map { $0 + "  ·  " }.joined().map { String($0) as NSString }
        let widths = letters.map { $0.size(withAttributes: style).width }
        let length = widths.reduce(0, +)
        // As many times as fits, then spread a little so the last word meets the first.
        let times = max(1, (2 * .pi * radius / length).rounded())
        let spread = 2 * .pi / (length * times)

        return UIGraphicsImageRenderer(size: CGSize(width: side, height: side)).image { renderer in
            let context = renderer.cgContext
            context.translateBy(x: side / 2, y: side / 2)
            context.rotate(by: ring * 1.9)
            for _ in 0..<Int(times) {
                for (letter, width) in zip(letters, widths) {
                    context.rotate(by: width * spread / 2)
                    letter.draw(at: CGPoint(x: -width / 2, y: -radius - font.lineHeight / 2), withAttributes: style)
                    context.rotate(by: width * spread / 2)
                }
            }
        }
    }
}
