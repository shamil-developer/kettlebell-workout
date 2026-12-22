import Foundation

/// An exercise owns its frame order and hold durations, independent of playback.
struct FrameSequence {
    struct Frame {
        let name: String
        let durationMilliseconds: Int
    }

    let folder: String
    let frames: [Frame]

    init(folder: String, frames: [Frame]) {
        precondition(!frames.isEmpty && frames.allSatisfy { $0.durationMilliseconds > 0 })
        self.folder = folder
        self.frames = frames
    }

    static let swing = FrameSequence(folder: "kettlebell-swing", frames: [
        Frame(name: "start", durationMilliseconds: 380),
        Frame(name: "mid", durationMilliseconds: 180),
        Frame(name: "end", durationMilliseconds: 360),
        Frame(name: "mid", durationMilliseconds: 260)
    ])

    static let squat = FrameSequence(folder: "kettlebell-goblet-squat", frames: [
        Frame(name: "start", durationMilliseconds: 500),
        Frame(name: "mid", durationMilliseconds: 250),
        Frame(name: "end", durationMilliseconds: 600),
        Frame(name: "mid", durationMilliseconds: 250)
    ])
    static let deadlift = FrameSequence(folder: "kettlebell-romanian-deadlift", frames: [
        Frame(name: "start", durationMilliseconds: 650),
        Frame(name: "mid", durationMilliseconds: 450),
        Frame(name: "end", durationMilliseconds: 750),
        Frame(name: "mid", durationMilliseconds: 350)
    ])
    static let press = FrameSequence(folder: "kettlebell-press", frames: [
        Frame(name: "start", durationMilliseconds: 500),
        Frame(name: "mid", durationMilliseconds: 300),
        Frame(name: "end", durationMilliseconds: 650),
        Frame(name: "mid", durationMilliseconds: 300)
    ])
    static let row = FrameSequence(folder: "kettlebell-row", frames: [
        Frame(name: "start", durationMilliseconds: 520),
        Frame(name: "mid", durationMilliseconds: 220),
        Frame(name: "end", durationMilliseconds: 460),
        Frame(name: "mid", durationMilliseconds: 300)
    ])
    static let catalog = [swing, squat, deadlift, press, row]

    var durationMilliseconds: Int {
        frames.reduce(0) { $0 + $1.durationMilliseconds }
    }

    func frame(at elapsed: TimeInterval) -> Frame {
        frame(atMilliseconds: Int(max(0, elapsed) * 1000))
    }

    func frame(atMilliseconds elapsed: Int) -> Frame {
        var offset = max(0, elapsed) % durationMilliseconds
        for frame in frames {
            if offset < frame.durationMilliseconds { return frame }
            offset -= frame.durationMilliseconds
        }
        return frames[0]
    }
}
