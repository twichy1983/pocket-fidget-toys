import CoreMotion

/// The motion sensor, for shaking the globe and tilting the glitter. It only runs while a toy that uses it is out.
@MainActor
final class Motion {
    /// x, y and z in units of gravity. The last one is called when the page has them, so it never falls behind.
    var moved: ((Double, Double, Double, @escaping () -> Void) -> Void)?

    private let sensor = CMMotionManager()
    private var wanted = false
    private var told = false
    private var busy = false

    /// A new page has not heard from the sensor yet.
    func reset() {
        sensor.stopAccelerometerUpdates()
        wanted = false
        told = false
        busy = false
    }

    func setWanted(_ yes: Bool) {
        wanted = yes
        // The page shows its tilt button once it has heard from the sensor, so it always gets one reading.
        if wanted || !told {
            start()
        } else {
            sensor.stopAccelerometerUpdates()
        }
    }

    private func start() {
        guard sensor.isAccelerometerAvailable, !sensor.isAccelerometerActive else { return }
        sensor.accelerometerUpdateInterval = 1.0 / 60
        sensor.startAccelerometerUpdates(to: .main) { [weak self] reading, _ in
            guard let pull = reading?.acceleration else { return }
            MainActor.assumeIsolated { self?.pass(pull) }
        }
    }

    private func pass(_ pull: CMAcceleration) {
        guard !busy else { return }
        busy = true
        moved?(pull.x, pull.y, pull.z) { [weak self] in self?.busy = false }
        told = true
        if !wanted { sensor.stopAccelerometerUpdates() }
    }
}
