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
        Frame(name: "frame-3", durationMilliseconds: 380),
        Frame(name: "frame-2", durationMilliseconds: 180),
        Frame(name: "frame-1", durationMilliseconds: 360),
        Frame(name: "frame-2", durationMilliseconds: 260)
    ])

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
