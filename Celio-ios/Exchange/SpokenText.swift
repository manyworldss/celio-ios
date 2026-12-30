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
            .accessibilityLabel(Text(spoken))
    }

    /// What VoiceOver reads, in the right language. The words on screen don't carry the language,
    /// because iPhone would then hyphenate the German ones.
    private var spoken: AttributedString {
        var spoken = AttributedString(sentences.joined(separator: " "))
        spoken.languageIdentifier = language.rawValue
        return spoken
    }

    /// The words are the same while they're being read, so no line can break differently.
    private var text: AttributedString {
        var text = AttributedString()
        for (offset, sentence) in sentences.enumerated() {
            let isLast = offset == sentences.count - 1
            let sentence = isLast ? sentence.settled : sentence.keepingPunctuationAttached + " "
            let split = voice.clip == clip ? sentence.end(ofWord: said(offset)) : sentence.endIndex
            text += colored(sentence[..<split], color) + colored(sentence[split...], color.opacity(0.58))
        }
        return text
    }

    private func said(_ offset: Int) -> Int {
        voice.said.indices.contains(first + offset) ? voice.said[first + offset] : 0
    }

    private func colored(_ words: Substring, _ color: Color) -> AttributedString {
        var words = AttributedString(words)
        words.foregroundColor = color
        return words
    }
}
