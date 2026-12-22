import Foundation

enum Exercise: String, CaseIterable, Codable {
    case swing, squat, deadlift, press, row

    var sequence: FrameSequence {
        switch self {
        case .swing: .swing
        case .squat: .squat
        case .deadlift: .deadlift
        case .press: .press
        case .row: .row
        }
    }

    var preview: String { "end" }

    var title: String {
        switch self {
        case .swing: "Kettlebell swing"
        case .squat: "Goblet squat"
        case .deadlift: "Romanian deadlift"
        case .press: "Kettlebell overhead press"
        case .row: "Kettlebell row"
        }
    }

    var subtitle: String {
        switch self {
        case .press: "One-handed"
        case .row: "One-handed · Bent over"
        default: "Two-handed"
        }
    }

    var summary: String {
        switch self {
        case .swing: "A powerful hip hinge for full-body conditioning."
        case .squat: "Train the legs and glutes with the bell held at the chest."
        case .deadlift: "Train the glutes and hamstrings with a controlled hip hinge."
        case .press: "Build shoulder and arm strength with a strict press."
        case .row: "Train the back with a single-arm bent-over row."
        }
    }

    var technique: String {
        switch self {
        case .swing: ""
        case .squat: "Hold the bell close to your chest with both hands. Bend your knees and hips, keeping your feet planted and knees in line with your toes. Descend only as far as you can control, then stand tall."
        case .deadlift: "Stand with the bell in both hands in front of your thighs. Keep a slight knee bend and push the hips back with a neutral spine. Lower within your comfortable range, then extend the hips to stand."
        case .press: "Hold the bell at one shoulder with a neutral wrist. Brace your torso and press overhead without pushing with the legs or arching the lower back. Lower under control and repeat on the other side."
        case .row: "Stand with slightly bent knees and hinge at your hips. Grip the bell with one hand, keep your spine neutral and pull toward your hip without twisting. Lower the bell to the floor under control and repeat on the other side."
        }
    }

    var artworkCredit: String { "Original generated exercise illustrations" }

    var artworkURL: URL? { nil }

    var techniqueURL: URL {
        switch self {
        case .swing: URL(string: "https://www.acefitness.org/continuing-education/certified/january-2025/8788/the-ace-do-it-better-series-the-two-handed-kettlebell-swing/")!
        case .squat: URL(string: "https://www.acefitness.org/resources/pros/expert-articles/5269/how-to-get-started-with-kettlebells/")!
        case .deadlift: URL(string: "https://www.acefitness.org/resources/pros/expert-articles/7963/what-is-the-difference-between-romanian-deadlift-vs-deadlift/")!
        case .press: URL(string: "https://www.acefitness.org/resources/everyone/exercise-library/395/single-arm-overhead-press/")!
        case .row: URL(string: "https://www.acefitness.org/continuing-education/certified/february-2020/7457/nt-loop-an-ace-integrated-fitness-training-model-reg-workout/")!
        }
    }
}
