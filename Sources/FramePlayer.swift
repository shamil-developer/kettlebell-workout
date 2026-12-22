import SwiftUI
import AppKit

struct FramePlayer: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let sequence: FrameSequence
    private let elapsed: TimeInterval?
    private let startedAt = Date()

    init(sequence: FrameSequence, elapsed: TimeInterval? = nil) {
        self.sequence = sequence
        self.elapsed = elapsed
    }

    var body: some View {
        if let elapsed {
            artwork(at: elapsed)
        } else {
            TimelineView(.periodic(from: startedAt, by: 0.05)) { context in
                artwork(at: context.date.timeIntervalSince(startedAt))
            }
        }
    }

    @ViewBuilder
    private func artwork(at elapsed: TimeInterval) -> some View {
        let frame = reduceMotion ? sequence.frames[0] : sequence.frame(at: elapsed)
        if let image = Self.artwork(folder: sequence.folder, name: frame.name) {
            Image(nsImage: image)
                .resizable()
                .scaledToFit()
                .padding(16)
                .accessibilityLabel("Exercise movement frames")
        } else {
            Text("Illustration unavailable")
                .foregroundStyle(.white)
        }
    }

    static func artwork(folder: String, name: String) -> NSImage? {
        images["\(folder)/\(name)"]
    }

    private static let images: [String: NSImage] = {
        var images: [String: NSImage] = [:]
        for sequence in FrameSequence.catalog {
          for frame in sequence.frames {
            let key = "\(sequence.folder)/\(frame.name)"
            guard images[key] == nil,
                  let url = Bundle.main.resourceURL?.appendingPathComponent("ExerciseFrames/\(key).png"),
                  let image = NSImage(contentsOf: url) else { continue }
            images[key] = image
          }
        }
        return images
    }()
}
