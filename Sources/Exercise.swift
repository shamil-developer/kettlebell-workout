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

    var preview: String {
        switch self {
        case .swing: "frame-1"
        case .deadlift: "frame-1"
        case .squat, .press, .row: "end"
        }
    }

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

    var artworkCredit: String {
        switch self {
        case .swing, .deadlift: "Artwork: Everkinetic / Bryl Lim · CC BY-SA 4.0"
        case .row: "Frames: Taco Fleur · CC BY-SA 4.0"
        default: "Illustrations: Open Exercise Illustrations · CC0"
        }
    }

    var artworkURL: URL {
        switch self {
        case .swing: URL(string: "https://bryllim.github.io/workout-guide/exercises/kettlebell-swing/")!
        case .deadlift: URL(string: "https://github.com/bryllim/workout-guide/tree/main/packages/workout-guide/assets/kettlebell-romanian-deadlift")!
        case .row: URL(string: "https://commons.wikimedia.org/wiki/File:Kettlebell_Bent-over_Dead_Rows.webm")!
        default: URL(string: "https://github.com/hitmanrepo/open-exercise-illustrations/tree/main/images/\(sequence.folder)")!
        }
    }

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
