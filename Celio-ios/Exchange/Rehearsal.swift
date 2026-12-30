#if DEBUG
import Foundation

/// Opens Celio straight on one screen, for taking pictures. Debug builds only.
/// In the scheme's launch arguments: -startAt answers -exchangeLanguage fr
enum Rehearsal {
    static func begin(_ exchange: Exchange, _ voice: Voice) -> Bool {
        let settings = UserDefaults.standard
        guard let start = settings.string(forKey: "startAt") else { return false }
        switch start {
        case "welcome": exchange.open(.welcome)
        case "home": exchange.open(.home)
        case "sheet":
            exchange.open(.home)
            exchange.isChoosingLanguage = true
        case "card", "voice", "bright":
            exchange.open(.card)
            if start == "bright" { exchange.toggleBright() }
            if start == "voice" { voice.toggle(.card, in: exchange.language) }
        case "questions": exchange.open(.questions)
        case "answered":
            exchange.open(.questions)
            exchange.say(.no)
        case "answers":
            exchange.open(.questions)
            for answer in [Answer.no, .yes, .unsure] {
                exchange.say(answer)
                exchange.next()
            }
        case "note": exchange.open(.note)
        default: return false
        }
        return true
    }
}
#endif
