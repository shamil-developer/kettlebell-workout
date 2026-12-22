import Foundation

@main
struct WorkoutPlaybackTests {
    static func main() {
        var p = WorkoutPlayback(durations: [6, 4, 6])
        p.tick(at: 0)
        p.tick(at: 5.9)
        precondition(p.index == 0 && p.seconds == 1)
        p.tick(at: 6)
        precondition(p.index == 1 && p.seconds == 4)
        p.tick(at: 8)
        p.togglePause(at: 8)
        p.tick(at: 100)
        precondition(p.index == 1 && p.seconds == 2 && p.paused)
        p.togglePause(at: 100)
        p.tick(at: 102)
        precondition(p.index == 2 && p.seconds == 6)
        p.tick(at: 108)
        precondition(p.finished && p.seconds == 0)
        var lag = WorkoutPlayback(durations: [6, 4, 6])
        lag.tick(at: 0)
        lag.tick(at: 16)
        precondition(lag.finished && lag.seconds == 0)
        precondition(WorkoutPlayback(durations: []).finished)
        print("PASS: exact 16-second sequence, pause/resume, no implicit rest, delayed ticks")
    }
}
