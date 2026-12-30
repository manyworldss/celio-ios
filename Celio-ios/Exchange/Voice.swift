import AVFoundation
import Observation

/// One recording: the whole card, or one question with its three answers.
nonisolated enum VoiceClip: Hashable, Sendable {
    case card
    case question(Question)

    /// The name used in Phrases.json and in the file, as in "es-question1.mp3".
    var name: String {
        switch self {
        case .card: "card"
        case .question(let question): "question\(question.rawValue + 1)"
        }
    }
}

/// Plays a recording and keeps track of which word it's on.
/// It only starts when someone presses play.
@Observable
final class Voice {
    /// What's being read out, if anything.
    private(set) var clip: VoiceClip?
    /// How many words of each sentence have been said so far.
    private(set) var said: [Int] = []
    private(set) var loudness = 0.0
    private(set) var progress = 0.0
    /// How many times a recording wouldn't play.
    private(set) var failures = 0

    @ObservationIgnored private var player: AVAudioPlayer?
    @ObservationIgnored private var following: Task<Void, Never>?

    var isSpeaking: Bool { clip != nil }

    func toggle(_ clip: VoiceClip, in language: ExchangeLanguage) {
        if isSpeaking { stop() } else { play(clip, in: language) }
    }

    func stop() {
        guard isSpeaking else { return }
        following?.cancel()
        player?.stop()
        player = nil
        clip = nil
        (said, loudness, progress) = ([], 0, 0)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func play(_ clip: VoiceClip, in language: ExchangeLanguage) {
        guard let timing = language.phrases.voice[clip.name],
              let url = Bundle.main.url(forResource: "\(language.rawValue)-\(clip.name)", withExtension: "mp3")
        else { failures += 1; return }
        do {
            // Playback, so the card can be heard even when the ringer is off. Music steps aside for it.
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio, options: .duckOthers)
            try session.setActive(true)
            let player = try AVAudioPlayer(contentsOf: url)
            guard player.play() else { failures += 1; return }
            self.player = player
            self.clip = clip
            follow(timing)
        } catch {
            failures += 1
        }
    }

    private func follow(_ timing: VoiceTiming) {
        following = Task { [weak self] in
            while !Task.isCancelled {
                guard let self, let player = self.player, player.isPlaying else { break }
                let now = player.currentTime
                let said = timing.words.map { $0.count { $0 <= now } }
                if said != self.said { self.said = said }
                self.loudness = timing.loudness(at: now)
                self.progress = min(1, now / timing.duration)
                try? await Task.sleep(for: .milliseconds(33))
            }
            if !Task.isCancelled { self?.stop() }
        }
    }
}
