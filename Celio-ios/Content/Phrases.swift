import Foundation

/// Everything Celio says in one language, and when each recorded word starts.
///
/// The translations and the voice are made with AI. No native speaker or
/// clinician has checked them, so this content is for a design demo only.
nonisolated struct Phrases: Decodable, Sendable {
    let greeting: String
    let staffLabel: String
    /// Tells staff that AI translated the card. Empty in English, which isn't translated.
    let aiLabel: String
    let title: String
    let intro: [String]
    let care: [String]
    let thanks: String
    let questionCount: String
    let answerAloud: String
    let questions: [String]
    let answers: [String]
    let notes: [String]
    let myName: String
    let voice: [String: VoiceTiming]

    /// Read once from Phrases.json. A missing language is a broken build, never a reason to show another one.
    static let all: [ExchangeLanguage: Phrases] = {
        guard let url = Bundle.main.url(forResource: "Phrases", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let read = try? JSONDecoder().decode([String: Phrases].self, from: data)
        else { preconditionFailure("Phrases.json is missing or can't be read.") }
        var all: [ExchangeLanguage: Phrases] = [:]
        for language in ExchangeLanguage.allCases {
            guard let phrases = read[language.rawValue] else {
                preconditionFailure("Phrases.json has no \(language.englishName).")
            }
            all[language] = phrases
        }
        return all
    }()

    /// "Question 1 of 3", in this language.
    func count(_ question: Int) -> String {
        questionCount.replacing("#", with: "\(question + 1)")
    }

    /// The note for one kind of recipient, signed only if there's a name to sign with.
    func note(for recipient: Recipient, name: String?) -> String {
        var note = notes[recipient.rawValue]
        if let name { note += " " + myName.replacing("{name}", with: name) }
        return note.keepingPunctuationAttached
    }
}

/// When each word of a recording starts, in seconds, one list per sentence.
nonisolated struct VoiceTiming: Decodable, Sendable {
    let duration: Double
    let words: [[Double]]
    /// How loud the voice is, 0 to 99, twenty times a second.
    let loudness: [Int]

    func loudness(at time: Double) -> Double {
        let index = Int(time * 20)
        return loudness.indices.contains(index) ? Double(loudness[index]) / 99 : 0
    }
}

nonisolated extension String {
    /// French puts a space before ? ! : and ; and it must not break there.
    var keepingPunctuationAttached: String {
        replacing(/ (?<mark>[?!:;])/) { "\u{A0}\($0.output.mark)" }
    }
}
