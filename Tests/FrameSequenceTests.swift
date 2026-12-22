import Foundation

@main
struct FrameSequenceTests {
    static func main() {
        let swing = FrameSequence.swing
        precondition(swing.durationMilliseconds == 1180)
        let samples = [
            (-1, "start"), (0, "start"), (379, "start"),
            (380, "mid"), (559, "mid"), (560, "end"),
            (919, "end"), (920, "mid"), (1179, "mid"),
            (1180, "start"), (1200, "start"), (1740, "end")
        ]
        for (time, expected) in samples {
            precondition(swing.frame(atMilliseconds: time).name == expected,
                         "Wrong swing frame at \(time) ms")
        }

        let squat = FrameSequence.squat
        precondition(squat.durationMilliseconds == 1600)
        precondition(squat.frame(atMilliseconds: 0).name == "start")
        precondition(squat.frame(atMilliseconds: 500).name == "mid")
        precondition(squat.frame(atMilliseconds: 750).name == "end")
        precondition(squat.frame(atMilliseconds: 1350).name == "mid")
        precondition(squat.frame(atMilliseconds: 1600).name == "start")

        for sequence in FrameSequence.catalog {
            precondition(sequence.frames.map(\.name) == ["start", "mid", "end", "mid"])
            var boundary = 0
            for frame in sequence.frames {
                precondition(sequence.frame(atMilliseconds: boundary).name == frame.name)
                boundary += frame.durationMilliseconds
            }
            precondition(sequence.frame(atMilliseconds: boundary).name == "start")
            for name in ["start", "mid", "end"] {
                let path = "Resources/ExerciseFrames/\(sequence.folder)/\(name).png"
                precondition(FileManager.default.fileExists(atPath: path), "Missing frame: \(path)")
            }
        }

        let other = FrameSequence(folder: "example", frames: [
            .init(name: "a", durationMilliseconds: 100),
            .init(name: "b", durationMilliseconds: 700)
        ])
        precondition(other.frame(atMilliseconds: 99).name == "a")
        precondition(other.frame(atMilliseconds: 100).name == "b")
        precondition(other.frame(atMilliseconds: 799).name == "b")
        precondition(other.frame(atMilliseconds: 800).name == "a")
        print("PASS: frame boundaries, cycle wrap, and independent exercise timing (68 assertions)")
    }
}
