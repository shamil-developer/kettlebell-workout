import Foundation

@main
struct FrameSequenceTests {
    static func main() {
        let swing = FrameSequence.swing
        precondition(swing.durationMilliseconds == 1180)
        let samples = [
            (-1, "frame-3"), (0, "frame-3"), (379, "frame-3"),
            (380, "frame-2"), (559, "frame-2"), (560, "frame-1"),
            (919, "frame-1"), (920, "frame-2"), (1179, "frame-2"),
            (1180, "frame-3"), (1200, "frame-3"), (1740, "frame-1")
        ]
        for (time, expected) in samples {
            precondition(swing.frame(atMilliseconds: time).name == expected,
                         "Wrong swing frame at \(time) ms")
        }

        let other = FrameSequence(folder: "example", frames: [
            .init(name: "a", durationMilliseconds: 100),
            .init(name: "b", durationMilliseconds: 700)
        ])
        precondition(other.frame(atMilliseconds: 99).name == "a")
        precondition(other.frame(atMilliseconds: 100).name == "b")
        precondition(other.frame(atMilliseconds: 799).name == "b")
        precondition(other.frame(atMilliseconds: 800).name == "a")
        print("PASS: frame boundaries, cycle wrap, and independent exercise timing (17 assertions)")
    }
}
