import UIKit

/// Turns the page's vibrations, which are lengths in milliseconds, into the iPhone's taps.
@MainActor
final class Haptics {
    private let light = UIImpactFeedbackGenerator(style: .light)
    private let medium = UIImpactFeedbackGenerator(style: .medium)
    private let heavy = UIImpactFeedbackGenerator(style: .heavy)
    private var last = 0.0

    /// Lengths alternate between buzzing and waiting, like a web page's navigator.vibrate.
    func play(_ lengths: [Double]) {
        var wait = 0.0
        for (i, length) in lengths.prefix(9).enumerated() {
            if i % 2 == 0, length > 0 { tap(length, after: wait) }
            wait += length
        }
    }

    private func tap(_ length: Double, after wait: Double) {
        guard wait > 0 else { return tap(length) }
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(wait * 1_000_000))
            self?.tap(length)
        }
    }

    private func tap(_ length: Double) {
        let now = ProcessInfo.processInfo.systemUptime
        guard now - last > 0.025 else { return }
        last = now
        let generator: UIImpactFeedbackGenerator
        let strength: Double
        if length < 9 {
            generator = light
            strength = 0.35 + length * 0.07
        } else if length < 17 {
            generator = medium
            strength = 0.3 + length * 0.04
        } else {
            generator = heavy
            strength = min(1, 0.35 + length * 0.025)
        }
        generator.impactOccurred(intensity: CGFloat(strength))
        generator.prepare()
    }
}
