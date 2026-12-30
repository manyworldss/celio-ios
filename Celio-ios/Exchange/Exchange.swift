import Observation
import SwiftUI
import UIKit

nonisolated enum Screen: Hashable, Sendable {
    case opening, welcome, home, card, questions, answers, note

    /// The plate reads in all five languages here, instead of only the one you picked.
    var readsEveryRing: Bool { self == .opening || self == .welcome }
    var hasLanguageMenu: Bool { self == .card || self == .questions || self == .note }
}

/// One conversation at one table: which screen is open, and what staff have said so far.
/// Answers stay in memory and can always be changed. Nothing here is saved or sent.
@Observable
final class Exchange {
    private(set) var screen: Screen
    private(set) var language: ExchangeLanguage
    private(set) var question = Question.ingredients
    private(set) var answers: [Question: Answer] = [:]
    private(set) var recipient = Recipient.reservation
    private(set) var isReadingNoteInEnglish = false
    /// Plain black on white, for a dark dining room or tired eyes.
    private(set) var isBright = false

    var includesName = false
    var name = ""
    var isChoosingLanguage = false
    /// A finger is pulling the card down.
    var isCardPulled = false
    /// How many times the note has been copied, so the app can say so each time.
    private(set) var copies = 0

    /// Goes up with every change the plate should feel.
    private(set) var moment = 0
    /// How hard the last change pushes the rings on the plate, in degrees a second.
    private(set) var push = 0.0
    /// Which way the last question came from: 1 is forward, -1 is back.
    private(set) var direction = 1.0

    init(screen: Screen = .opening, language: ExchangeLanguage = .spanish) {
        self.screen = screen
        self.language = language
    }

    var phrases: Phrases { language.phrases }
    var answer: Answer? { answers[question] }
    var hasEveryAnswer: Bool { answers.count == Question.allCases.count }
    var isLastStep: Bool { hasEveryAnswer || question == Question.allCases.last }

    // MARK: Moving between screens

    func open(_ screen: Screen) {
        if screen == .home, self.screen == .answers { forgetAnswers() }
        if screen != .card { isBright = false }
        if screen == .note { isReadingNoteInEnglish = false }
        self.screen = screen
        move(push: screen == .home ? -120 : 150)
    }

    func speak(_ language: ExchangeLanguage) {
        guard language != self.language else { return }
        self.language = language
        move(push: 190)
    }

    func toggleBright() { isBright.toggle() }

    // MARK: Questions

    func say(_ answer: Answer) {
        answers[question] = answer
        move(push: 90)
    }

    func next() {
        guard !hasEveryAnswer else { return open(.answers) }
        let all = Question.allCases
        guard let to = question == all.last ? all.first(where: { answers[$0] == nil })
                                            : all[question.rawValue + 1] else { return }
        ask(to)
    }

    func back() {
        guard question != .ingredients else { return open(.card) }
        ask(Question.allCases[question.rawValue - 1])
    }

    /// From the summary: go back to one question. An unsure answer is cleared, so it can be asked again.
    func revisit(_ question: Question) {
        if answers[question] == .unsure { answers[question] = nil }
        self.question = question
        open(.questions)
    }

    private func ask(_ question: Question) {
        direction = question.rawValue > self.question.rawValue ? 1 : -1
        self.question = question
        move(push: 163 * direction)
    }

    private func forgetAnswers() {
        answers = [:]
        question = .ingredients
    }

    // MARK: The note

    /// What gets shared: always in the card's language, whatever is being read on screen.
    var note: String { note(in: language) }

    var noteLanguage: ExchangeLanguage { isReadingNoteInEnglish ? .english : language }
    var shownNote: String { note(in: noteLanguage) }

    private func note(in language: ExchangeLanguage) -> String {
        let signature = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return language.phrases.note(for: recipient, name: includesName && !signature.isEmpty ? signature : nil)
    }

    func copyNote() {
        UIPasteboard.general.string = note
        copies += 1
    }

    func write(to recipient: Recipient) {
        self.recipient = recipient
    }

    func toggleEnglishNote() {
        isReadingNoteInEnglish.toggle()
    }

    private func move(push: Double) {
        self.push = push
        moment += 1
    }
}
