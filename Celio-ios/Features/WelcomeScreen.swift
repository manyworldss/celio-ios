import SwiftUI

struct WelcomeScene: View {
    let start: () -> Void
    @Environment(StageLayout.self) private var layout

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text("Less explaining.").headline(.serif(size)).arrives(0)
                Text("More experiencing.").headline(.serifItalic(size)).arrives(1)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            Text("Celio tells restaurant staff about your celiac disease, in their language and out loud.")
                .foregroundStyle(CelioColor.onCardSoft)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 16)
                .padding(.bottom, 24)
                .padding(.trailing, 24)
                .arrives(2)
            Button("Get started", action: start)
                .buttonStyle(PillStyle(kind: .card))
                .padding(.horizontal, Metrics.edge - Metrics.text)
                .arrives(3)
            Text("No account. Works offline.")
                .font(.subheadline)
                .foregroundStyle(CelioColor.onCardSoft)
                .frame(maxWidth: .infinity)
                .padding(.top, 16)
                .arrives(4)
        }
        .padding(.horizontal, Metrics.text)
        .padding(.bottom, layout.bottom)
        .measuresWords(on: .welcome, in: layout)
        .frame(maxHeight: .infinity, alignment: .bottom)
    }

    private var size: CGFloat { layout.isCompact ? 44 : 52 }
}
