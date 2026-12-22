import AppKit

/// A cohesive set of short, soft workout cues.
@MainActor
enum WorkoutSound {
    private static var current: NSSound?
    private static let sounds: [String: NSSound] = {
        var result: [String: NSSound] = [:]
        for name in ["exercise", "rest", "complete", "preparation"] {
            if let url = Bundle.main.resourceURL?.appendingPathComponent("WorkoutSounds/\(name).wav"),
               let sound = NSSound(contentsOf: url, byReference: true) {
                result[name] = sound
            }
        }
        return result
    }()

    @discardableResult
    static func play(_ cue: WorkoutCue) -> Bool {
        stop()
        let name: String
        switch cue {
        case .exercise: name = "exercise"
        case .rest: name = "rest"
        case .preparation: name = "preparation"
        case .complete: name = "complete"
        }
        guard let sound = sounds[name] else { return false }
        current = sound
        return sound.play()
    }

    static func stop() {
        current?.stop()
        current = nil
    }
}
