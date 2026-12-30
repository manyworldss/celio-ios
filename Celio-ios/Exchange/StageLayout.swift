import Observation
import SwiftUI

/// Where the card and the plate sit. The plate is measured from the card's own corner.
nonisolated struct Place: Equatable, Sendable {
    var card: CGRect
    var corner: CGFloat
    var plate: CGPoint
    var radius: CGFloat

    /// Part of the way from here to another place, for pulling the card down with a finger.
    func toward(_ other: Place, by amount: CGFloat) -> Place {
        func mix(_ a: CGFloat, _ b: CGFloat) -> CGFloat { a + (b - a) * amount }
        return Place(card: CGRect(x: mix(card.minX, other.card.minX), y: mix(card.minY, other.card.minY),
                                  width: mix(card.width, other.card.width), height: mix(card.height, other.card.height)),
                     corner: mix(corner, other.corner),
                     plate: CGPoint(x: mix(plate.x, other.plate.x), y: mix(plate.y, other.plate.y)),
                     radius: mix(radius, other.radius))
    }
}

/// There is one card and one plate in the whole app, and they move between screens.
/// Each screen leaves a gap for the card and reports it here with the height of its words,
/// and this works out where both go.
@Observable
final class StageLayout {
    private(set) var size = CGSize.zero
    private(set) var top: CGFloat = 0
    private(set) var bottom: CGFloat = 0
    private(set) var gaps: [Screen: CGRect] = [:]
    private(set) var words: [Screen: CGFloat] = [:]

    /// iPhones with less room, such as the mini and the SE, get smaller type and buttons.
    var isCompact: Bool { size.height - top - bottom < 740 }
    /// Space under the top row of buttons.
    var gapUnderNav: CGFloat { isCompact ? 8 : 16 }
    var wordsTop: CGFloat { top + Metrics.nav + gapUnderNav }
    private var cardButtons: CGFloat { isCompact ? 104 : 120 }

    func fit(_ size: CGSize, safeArea: EdgeInsets) {
        let (top, bottom) = (safeArea.top, max(safeArea.bottom, Metrics.edge))
        guard (size, top, bottom) != (self.size, self.top, self.bottom) else { return }
        (self.size, self.top, self.bottom) = (size, top, bottom)
    }

    func leaveGap(_ gap: CGRect, on screen: Screen) {
        if gaps[screen] != gap { gaps[screen] = gap }
    }

    func measureWords(_ height: CGFloat, on screen: Screen) {
        if words[screen] != height { words[screen] = height }
    }

    /// The tallest the card's words can be and still leave the plate a good size.
    var roomForWords: CGFloat { size.height - bottom - 60 - 84 - 12 - wordsTop }
    var roomForQuestion: CGFloat { max(80, (gaps[.questions]?.height ?? 0) - 132) }

    func place(on screen: Screen) -> Place {
        let full = CGRect(origin: .zero, size: size)
        let gap = gaps[screen] ?? full
        let words = words[screen] ?? 0
        let edge = Metrics.edge

        switch screen {
        case .opening, .welcome:
            let above = size.height - words
            let widest: CGFloat = min(size.width / 2 - edge, PlateView.radius)
            let radius: CGFloat = max(80, min(widest, (above - top) / 2 - 10))
            let middle: CGFloat = screen == .opening ? size.height / 2 : top + (above - top) / 2
            return Place(card: full, corner: 0, plate: CGPoint(x: size.width / 2, y: middle), radius: radius)
        case .home:
            let radius = max(56, min(164, (gap.height - words) * 0.58))
            return Place(card: gap, corner: Metrics.cardCorner,
                         plate: CGPoint(x: gap.width - radius * 0.72, y: gap.height - radius * 0.56), radius: radius)
        case .card:
            let y = size.height - bottom - cardButtons / 2
            let room: CGFloat = y - wordsTop - words - 12
            let radius: CGFloat = min(isCompact ? 116 : 148, max(56, room))
            let buttons: CGFloat = edge + Metrics.sideButton + edge
            return Place(card: full, corner: 0, plate: CGPoint(x: size.width - buttons - radius, y: y), radius: radius)
        case .questions:
            let room: CGFloat = (gap.height - words - 12) / 1.74
            let radius: CGFloat = min(isCompact ? 92 : 108, max(64, room))
            return Place(card: gap, corner: Metrics.cardCorner,
                         plate: CGPoint(x: gap.width - radius * 0.74, y: gap.height - radius * 0.74), radius: radius)
        case .answers:
            // The card hangs down from above the screen, and the answers overlap its lower edge.
            let radius: CGFloat = isCompact ? 68 : 80
            let hidden = Metrics.hidden
            let card = CGRect(x: 0, y: -hidden, width: size.width, height: gap.minY + 48 + hidden)
            let plate = CGPoint(x: size.width - edge - radius, y: hidden + top + gapUnderNav + radius)
            return Place(card: card, corner: 40, plate: plate, radius: radius)
        case .note:
            let room: CGFloat = (gap.height - words - 12) / 1.56
            let radius = min(132, max(72, room))
            let y: CGFloat = room < 72 ? words + 12 + radius : gap.height - radius * 0.56
            let plate = CGPoint(x: gap.width - radius * 0.72, y: y)
            return Place(card: gap, corner: Metrics.cardCorner, plate: plate, radius: radius)
        }
    }

    /// The plate has slipped so far under a long note that the letters in its middle would be cut.
    var noteCoversPlate: Bool {
        let room: CGFloat = (gaps[.note]?.height ?? 0) - (words[.note] ?? 0) - 12
        return room / 1.56 < 72
    }
}
