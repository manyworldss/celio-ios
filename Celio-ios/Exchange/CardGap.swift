import SwiftUI

/// The space a screen leaves for the card.
struct CardGap: View {
    let screen: Screen
    @Environment(StageLayout.self) private var layout

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("stage")) } action: { layout.leaveGap($0, on: screen) }
            .accessibilityHidden(true)
    }
}

extension View {
    /// Reports how tall a screen's words are, so the plate can take the room that's left.
    func measuresWords(on screen: Screen, in layout: StageLayout) -> some View {
        onGeometryChange(for: CGFloat.self) { $0.size.height } action: { layout.measureWords($0, on: screen) }
    }
}
