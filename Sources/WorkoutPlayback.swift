import Foundation

/// Time is measured against a monotonic clock supplied by the caller.
struct WorkoutPlayback {
    let durations: [Int]
    private(set) var index = 0
    private(set) var remaining: Double
    private(set) var paused = false
    private var lastTime: Double?

    init(durations: [Int]) {
        self.durations = durations.map { max(1, $0) }
        remaining = Double(self.durations.first ?? 0)
    }

    var finished: Bool { index >= durations.count }
    var seconds: Int { Int(ceil(remaining)) }

    mutating func tick(at time: Double) {
        guard !paused, !finished else { return }
        guard let previous = lastTime else {
            lastTime = time
            return
        }
        var elapsed = max(0, time - previous)
        lastTime = time
        while !finished && elapsed >= remaining {
            elapsed -= remaining
            index += 1
            remaining = finished ? 0 : Double(durations[index])
        }
        if !finished { remaining -= elapsed }
    }

    mutating func togglePause(at time: Double) {
        guard !finished else { return }
        if paused {
            paused = false
            lastTime = time
        } else {
            tick(at: time)
            if !finished { paused = true }
            lastTime = nil
        }
    }
}
