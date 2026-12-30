import SwiftUI

/// Sentences that light up word by word as the voice reads them.
struct SpokenText: View {
    let sentences: [String]
    /// Which sentence of the recording the first one is.
    let first: Int
    let clip: VoiceClip
    let language: ExchangeLanguage
    let color: Color

    @Environment(Voice.self) private var voice

    var body: some View {
        Text(text)
            .animation(.easeOut(duration: 0.2), value: voice.said)
            .accessibilityLabel(Text(plain))
    }

    private var plain: AttributedString {
        var plain = AttributedString(sentences.joined(separator: " ").keepingPunctuationAttached)
        plain.languageIdentifier = language.rawValue
        return plain
    }

    private var text: AttributedString {
        guard voice.clip == clip else {
            var text = plain
            text.foregroundColor = color
            return text
        }
        var text = AttributedString()
        for (offset, sentence) in sentences.enumerated() {
            let said = voice.said.indices.contains(first + offset) ? voice.said[first + offset] : 0
            for (index, word) in sentence.split(separator: " ").enumerated() {
                var word = AttributedString(String(word))
                word.foregroundColor = color.opacity(index < said ? 1 : 0.58)
                if !text.characters.isEmpty {
                    // The same spaces as before, so no line can break differently while it's being read.
                    text += AttributedString("?!:;".contains(String(word.characters.prefix(1))) ? "\u{A0}" : " ")
                }
                text += word
            }
        }
        text.languageIdentifier = language.rawValue
        return text
    }
}
