import Foundation

/// What staff can answer. "Not sure" is a full answer, because a guess can make someone sick.
nonisolated enum Answer: Int, CaseIterable, Identifiable, Sendable {
    case yes, no, unsure

    var id: Int { rawValue }

    var english: String {
        switch self {
        case .yes: "Yes"
        case .no: "No"
        case .unsure: "Not sure"
        }
    }
}

/// The three questions, and what each answer means in English.
nonisolated enum Question: Int, CaseIterable, Identifiable, Sendable {
    case ingredients, preparation, fryer

    var id: Int { rawValue }

    /// The question in English, for the person holding the phone.
    var english: String { ExchangeLanguage.english.phrases.questions[rawValue] }

    /// A plain statement of what staff said. It repeats their answer and never judges the meal.
    func statement(for answer: Answer) -> String? {
        switch (self, answer) {
        case (.ingredients, .yes): "It contains wheat, barley, rye, or oats."
        case (.ingredients, .no): "It does not contain wheat, barley, rye, or oats."
        case (.preparation, .yes): "It can be prepared with clean utensils and a clean surface."
        case (.preparation, .no): "It cannot be prepared with clean utensils and a clean surface."
        case (.fryer, .yes): "It is fried in a shared fryer."
        case (.fryer, .no): "It is not fried in a shared fryer."
        case (_, .unsure): nil
        }
    }
}

/// Who a note is for. The order matches the notes in Phrases.json.
nonisolated enum Recipient: Int, CaseIterable, Identifiable, Sendable {
    case reservation, host, delivery

    var id: Int { rawValue }

    var name: String {
        switch self {
        case .reservation: "Reservation"
        case .host: "Dinner host"
        case .delivery: "Delivery"
        }
    }

    var reminder: String {
        switch self {
        case .reservation: "This doesn’t confirm your meal. Wait for the restaurant to reply."
        case .host: "It’s still a good idea to talk to your host about the menu."
        case .delivery: "This doesn’t confirm your order. Wait for the kitchen to reply."
        }
    }
}
