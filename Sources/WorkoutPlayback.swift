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

enum WorkoutCue: Equatable {
    case exercise, rest, preparation, complete

    static func start(restBlocks: [Bool]) -> Self? {
        restBlocks.first.map { $0 ? .rest : .exercise }
    }

    static func transition(from previous: WorkoutPlayback, to current: WorkoutPlayback, restBlocks: [Bool]) -> Self? {
        guard !previous.paused, !current.paused, !previous.finished else { return nil }
        if current.finished { return .complete }
        guard restBlocks.indices.contains(current.index) else { return nil }
        if previous.index != current.index {
            return restBlocks[current.index] ? .rest : .exercise
        }
        if (1...3).contains(current.seconds),
           current.seconds < previous.seconds {
            return .preparation
        }
        return nil
    }
}
