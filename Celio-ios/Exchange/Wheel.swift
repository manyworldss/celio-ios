import Observation
import QuartzCore

/// Turns the five rings on the plate. They only move when something happens:
/// a tap gives them a push that dies away, and the voice turns the ring it's reading.
@Observable
final class Wheel {
    /// One angle per language, in degrees, from the outside in.
    private(set) var angles = [Double](repeating: 0, count: ExchangeLanguage.allCases.count)

    @ObservationIgnored var language = ExchangeLanguage.spanish
    /// Set when Reduce Motion is on.
    @ObservationIgnored var staysStill = false
    @ObservationIgnored private var speeds = [Double](repeating: 0, count: ExchangeLanguage.allCases.count)
    @ObservationIgnored private var link: CADisplayLink?
    @ObservationIgnored private var last = 0.0
    @ObservationIgnored private let voice: Voice

    init(voice: Voice) { self.voice = voice }

    /// Neighbouring rings turn opposite ways, and the inner ones turn less.
    func push(_ speed: Double) {
        guard !staysStill, speed != 0 else { return }
        for ring in speeds.indices {
            speeds[ring] += speed * (ring.isMultiple(of: 2) ? 1 : -1) * (1 - Double(ring) * 0.1)
        }
        start()
    }

    func followVoice() {
        if !staysStill { start() }
    }

    private func start() {
        guard link == nil else { return }
        last = CACurrentMediaTime()
        let link = CADisplayLink(target: self, selector: #selector(step))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    @objc private func step(_ link: CADisplayLink) {
        let now = link.targetTimestamp
        let passed = min(0.12, max(0, now - last))
        last = now
        var turned = angles
        for (ring, language) in ExchangeLanguage.allCases.enumerated() {
            if voice.isSpeaking {
                let wanted = language == self.language ? 8 + voice.loudness * 52 : -3
                speeds[ring] += (wanted - speeds[ring]) * min(1, passed * 9)
            } else {
                speeds[ring] *= exp(-passed * 2.6)
            }
            turned[ring] += speeds[ring] * passed
        }
        angles = turned
        if !voice.isSpeaking, speeds.allSatisfy({ abs($0) < 0.4 }) {
            link.invalidate()
            self.link = nil
        }
    }
}
