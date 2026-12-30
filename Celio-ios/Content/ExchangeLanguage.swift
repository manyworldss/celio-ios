import Foundation

/// The five languages the card speaks. What it says in each is in Phrases.json.
nonisolated enum ExchangeLanguage: String, CaseIterable, Identifiable, Sendable {
    case english = "en"
    case spanish = "es"
    case portuguese = "pt"
    case french = "fr"
    case german = "de"

    var id: String { rawValue }

    /// The two letters on the plate.
    var code: String { rawValue.uppercased() }

    var phrases: Phrases { Phrases.all[self]! }

    var nativeName: String {
        switch self {
        case .english: "English"
        case .spanish: "Español"
        case .portuguese: "Português"
        case .french: "Français"
        case .german: "Deutsch"
        }
    }

    var englishName: String {
        switch self {
        case .english: "English"
        case .spanish: "Spanish"
        case .portuguese: "Portuguese"
        case .french: "French"
        case .german: "German"
        }
    }
}
