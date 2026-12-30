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
        case "tour": Task { await tour(exchange, voice) }
        default: return false
        }
        return true
    }

    /// Walks through every screen by itself, for filming how things move.
    private static func tour(_ exchange: Exchange, _ voice: Voice) async {
        func then(_ seconds: Double, _ step: () -> Void) async {
            try? await Task.sleep(for: .seconds(seconds))
            step()
        }
        await then(1) { exchange.open(.welcome) }
        await then(1.5) { exchange.open(.home) }
        await then(1.5) { exchange.open(.card) }
        await then(1.5) { voice.toggle(.card, in: exchange.language) }
        await then(2) { voice.stop() }
        await then(0.5) { exchange.toggleBright() }
        await then(4) { exchange.toggleBright() }
        await then(1) { exchange.speak(.german) }
        await then(1.5) { exchange.open(.questions) }
        for answer in [Answer.no, .yes, .unsure] {
            await then(1.5) { exchange.say(answer) }
            await then(1) { exchange.next() }
        }
        await then(2) { exchange.open(.home) }
        await then(1.5) { exchange.open(.note) }
        await then(1.5) { exchange.write(to: .host) }
        await then(1.5) { exchange.open(.home) }
    }
}
#endif
