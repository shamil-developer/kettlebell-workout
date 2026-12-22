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
    static let bottomsUpClean = FrameSequence(folder: "kettlebell-bottoms-up-clean", frames: [
        Frame(name: "01", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280),
        Frame(name: "03", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280)
    ])
    static let clean = FrameSequence(folder: "kettlebell-clean", frames: [
        Frame(name: "01", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280),
        Frame(name: "03", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280)
    ])
    static let singleArmSwing = FrameSequence(folder: "kettlebell-single-arm-swing", frames: [
        Frame(name: "01", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280),
        Frame(name: "03", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280)
    ])
    static let alternatingSwing = FrameSequence(folder: "kettlebell-alternating-swing", frames: [
        Frame(name: "01", durationMilliseconds: 300),
        Frame(name: "02", durationMilliseconds: 220),
        Frame(name: "03", durationMilliseconds: 220),
        Frame(name: "04", durationMilliseconds: 300),
        Frame(name: "03", durationMilliseconds: 220),
        Frame(name: "02", durationMilliseconds: 220)
    ])
    static let sumoHighPull = FrameSequence(folder: "kettlebell-sumo-high-pull", frames: [
        Frame(name: "01", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320),
        Frame(name: "03", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320)
    ])
    static let goodMorning = FrameSequence(folder: "kettlebell-good-morning", frames: [
        Frame(name: "01", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280),
        Frame(name: "03", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280)
    ])
    static let singleArmDeadlift = FrameSequence(folder: "kettlebell-single-arm-deadlift", frames: [
        Frame(name: "01", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280),
        Frame(name: "03", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280)
    ])
    static let singleLegDeadlift = FrameSequence(folder: "kettlebell-single-leg-deadlift", frames: [
        Frame(name: "01", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320),
        Frame(name: "03", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320)
    ])
    static let sumoDeadlift = FrameSequence(folder: "kettlebell-sumo-deadlift", frames: [
        Frame(name: "01", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320),
        Frame(name: "03", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320)
    ])
    static let rackedSquat = FrameSequence(folder: "kettlebell-racked-squat", frames: [
        Frame(name: "01", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320),
        Frame(name: "03", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320)
    ])
    static let rackedReverseLunge = FrameSequence(folder: "kettlebell-racked-reverse-lunge", frames: [
        Frame(name: "01", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320),
        Frame(name: "03", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320)
    ])
    static let bobAndWeave = FrameSequence(folder: "kettlebell-bob-and-weave", frames: [
        Frame(name: "01", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320),
        Frame(name: "03", durationMilliseconds: 320),
        Frame(name: "04", durationMilliseconds: 420),
        Frame(name: "03", durationMilliseconds: 320),
        Frame(name: "02", durationMilliseconds: 320)
    ])
    static let tacticalLunge = FrameSequence(folder: "kettlebell-tactical-lunge", frames: [
        Frame(name: "01", durationMilliseconds: 280),
        Frame(name: "02", durationMilliseconds: 280),
        Frame(name: "03", durationMilliseconds: 280),
        Frame(name: "04", durationMilliseconds: 280),
        Frame(name: "03", durationMilliseconds: 280),
        Frame(name: "02", durationMilliseconds: 280)
    ])
    static let doubleLunge = FrameSequence(folder: "kettlebell-double-lunge", frames: [
        Frame(name: "01", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280),
        Frame(name: "03", durationMilliseconds: 280),
        Frame(name: "04", durationMilliseconds: 280),
        Frame(name: "05", durationMilliseconds: 380)
    ])
    static let sideLunge = FrameSequence(folder: "kettlebell-side-lunge", frames: [
        Frame(name: "01", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320),
        Frame(name: "03", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320)
    ])
    static let overheadSquat = FrameSequence(folder: "kettlebell-overhead-squat", frames: [
        Frame(name: "01", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320),
        Frame(name: "03", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320)
    ])
    static let overheadReverseLunge = FrameSequence(folder: "kettlebell-overhead-reverse-lunge", frames: [
        Frame(name: "01", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320),
        Frame(name: "03", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320)
    ])
    static let halo = FrameSequence(folder: "kettlebell-halo", frames: [
        Frame(name: "01", durationMilliseconds: 280),
        Frame(name: "02", durationMilliseconds: 280),
        Frame(name: "03", durationMilliseconds: 280),
        Frame(name: "04", durationMilliseconds: 280)
    ])
    static let pushPress = FrameSequence(folder: "kettlebell-push-press", frames: [
        Frame(name: "01", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280),
        Frame(name: "03", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280)
    ])
    static let bottomsUpPress = FrameSequence(folder: "kettlebell-bottoms-up-press", frames: [
        Frame(name: "01", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280),
        Frame(name: "03", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280)
    ])
    static let twoHandCurl = FrameSequence(folder: "kettlebell-two-hand-curl", frames: [
        Frame(name: "01", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280),
        Frame(name: "03", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280)
    ])
    static let overheadTricepsExtension = FrameSequence(folder: "kettlebell-overhead-triceps-extension", frames: [
        Frame(name: "01", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280),
        Frame(name: "03", durationMilliseconds: 380),
        Frame(name: "02", durationMilliseconds: 280)
    ])
    static let slingshot = FrameSequence(folder: "kettlebell-slingshot", frames: [
        Frame(name: "01", durationMilliseconds: 280),
        Frame(name: "02", durationMilliseconds: 280),
        Frame(name: "03", durationMilliseconds: 280),
        Frame(name: "04", durationMilliseconds: 280)
    ])
    static let russianTwist = FrameSequence(folder: "kettlebell-russian-twist", frames: [
        Frame(name: "01", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320),
        Frame(name: "03", durationMilliseconds: 420),
        Frame(name: "02", durationMilliseconds: 320)
    ])
    static let twoHandSquatPress = FrameSequence(folder: "kettlebell-two-hand-squat-press", frames: [
        Frame(name: "01", durationMilliseconds: 350),
        Frame(name: "02", durationMilliseconds: 450),
        Frame(name: "03", durationMilliseconds: 260),
        Frame(name: "04", durationMilliseconds: 450)
    ])
    static let cleanPushPress = FrameSequence(folder: "kettlebell-clean-push-press", frames: [
        Frame(name: "01", durationMilliseconds: 350),
        Frame(name: "02", durationMilliseconds: 320),
        Frame(name: "03", durationMilliseconds: 250),
        Frame(name: "04", durationMilliseconds: 450),
        Frame(name: "05", durationMilliseconds: 320)
    ])
    static let cleanSquatPress = FrameSequence(folder: "kettlebell-clean-squat-press", frames: [
        Frame(name: "01", durationMilliseconds: 320),
        Frame(name: "02", durationMilliseconds: 320),
        Frame(name: "03", durationMilliseconds: 500),
        Frame(name: "04", durationMilliseconds: 320),
        Frame(name: "05", durationMilliseconds: 450),
        Frame(name: "04", durationMilliseconds: 320)
    ])
    static let catalog = [swing, squat, deadlift, press, row,
        bottomsUpClean, clean, singleArmSwing, alternatingSwing, sumoHighPull,
        goodMorning, singleArmDeadlift, singleLegDeadlift, sumoDeadlift, rackedSquat,
        rackedReverseLunge, bobAndWeave, tacticalLunge, doubleLunge, sideLunge,
        overheadSquat, overheadReverseLunge, halo, pushPress, bottomsUpPress,
        twoHandCurl, overheadTricepsExtension, slingshot, russianTwist, twoHandSquatPress,
        cleanPushPress, cleanSquatPress
    ]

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
