import Foundation

@main
struct WorkoutPlaybackTests {
    static func main() {
        let compact = PlaybackLayout(viewport: CGSize(width: 660, height: 292))
        let normal = PlaybackLayout(viewport: CGSize(width: 920, height: 430))
        let full = PlaybackLayout(viewport: CGSize(width: 1280, height: 670))
        precondition(compact.compact && !normal.compact && !full.compact)
        precondition(compact.artHeight < normal.artHeight && normal.artHeight < full.artHeight)
        precondition(compact.timerSize < normal.timerSize && normal.timerSize < full.timerSize)
        precondition(compact.titleSize < normal.titleSize && normal.titleSize < full.titleSize)
        precondition(compact.nextSize < normal.nextSize && normal.nextSize < full.nextSize)
        precondition(compact.artHeight + 2 * compact.cardPadding + compact.progressHeight < compact.viewport.height)
        precondition(full.timerSize <= PlaybackDesign.maximumTimerSize && full.artHeight <= PlaybackDesign.maximumArtHeight)
        print("PASS: responsive playback design tokens at compact, normal, and full-screen viewport sizes")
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
        let flags = [false, true, false]
        precondition(WorkoutCue.start(restBlocks: flags) == .exercise)
        var cuePlayback = WorkoutPlayback(durations: [6, 4, 6])
        cuePlayback.tick(at: 0)
        var before = cuePlayback
        cuePlayback.tick(at: 3)
        precondition(WorkoutCue.transition(from: before, to: cuePlayback, restBlocks: flags) == .preparation)
        before = cuePlayback
        cuePlayback.tick(at: 6)
        precondition(WorkoutCue.transition(from: before, to: cuePlayback, restBlocks: flags) == .rest)
        before = cuePlayback
        cuePlayback.tick(at: 7)
        precondition(WorkoutCue.transition(from: before, to: cuePlayback, restBlocks: flags) == .preparation)
        before = cuePlayback
        cuePlayback.tick(at: 7.1)
        precondition(WorkoutCue.transition(from: before, to: cuePlayback, restBlocks: flags) == nil)
        before = cuePlayback
        cuePlayback.tick(at: 10)
        precondition(WorkoutCue.transition(from: before, to: cuePlayback, restBlocks: flags) == .exercise)
        before = cuePlayback
        cuePlayback.tick(at: 13)
        precondition(WorkoutCue.transition(from: before, to: cuePlayback, restBlocks: flags) == .preparation)
        before = cuePlayback
        cuePlayback.tick(at: 16)
        precondition(WorkoutCue.transition(from: before, to: cuePlayback, restBlocks: flags) == .complete)
        print("PASS: exact 16-second sequence, pause/resume, no implicit rest, delayed ticks, distinct sound cues")
    }
}
