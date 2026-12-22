import SwiftUI
import AppKit

struct FramePlayer: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let sequence: FrameSequence
    private let startedAt = Date()

    var body: some View {
        TimelineView(.periodic(from: startedAt, by: 0.05)) { context in
            let frame = reduceMotion ? sequence.frames[0] : sequence.frame(at: context.date.timeIntervalSince(startedAt))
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
