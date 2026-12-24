import Foundation

/// Relative complexity of the movement technique and coordination, independent
/// of weight, fitness, or a promise of safety for an individual.
enum ExerciseDifficulty: String, CaseIterable {
    case beginner, intermediate, advanced

    var title: String { "exercise.difficulty.\(rawValue)" }
}

/// Tag metadata is independent of technique difficulty and persisted workouts.
struct ExerciseTag: Identifiable, Hashable {
    let id: String
    let title: String
    let symbol: String
    let lightColor: UInt32
    let darkColor: UInt32

    static let cardio = Self(id: "cardio", title: "exercise.tag.cardio", symbol: "heart.fill",
                             lightColor: 0x007D91, darkColor: 0x67D1DF)
    static let builtIn = [cardio]
}

enum Exercise: String, CaseIterable {
    case swing, squat, deadlift, press, row
    case bottomsUpClean
    case clean
    case singleArmSwing
    case alternatingSwing
    case sumoHighPull
    case goodMorning
    case singleArmDeadlift
    case singleLegDeadlift
    case sumoDeadlift
    case rackedSquat
    case rackedReverseLunge
    case bobAndWeave
    case tacticalLunge
    case doubleLunge
    case sideLunge
    case overheadSquat
    case overheadReverseLunge
    case halo
    case pushPress
    case bottomsUpPress
    case twoHandCurl
    case overheadTricepsExtension
    case slingshot
    case russianTwist
    case twoHandSquatPress
    case cleanPushPress
    case cleanSquatPress

    /// A movement may have multiple tags; this initial built-in assignment marks
    /// movements especially suitable for sustained whole-body conditioning.
    var tags: [ExerciseTag] {
        switch self {
        case .swing, .singleArmSwing, .alternatingSwing, .clean, .bobAndWeave,
             .doubleLunge, .twoHandSquatPress, .cleanPushPress, .cleanSquatPress:
            [.cardio]
        default:
            []
        }
    }

    var difficulty: ExerciseDifficulty {
        switch self {
        case .squat, .deadlift, .row, .goodMorning, .singleArmDeadlift,
             .sumoDeadlift, .bobAndWeave, .halo, .twoHandCurl,
             .overheadTricepsExtension, .slingshot:
            .beginner
        case .swing, .press, .clean, .singleArmSwing, .alternatingSwing,
             .sumoHighPull, .singleLegDeadlift, .rackedSquat, .rackedReverseLunge,
             .tacticalLunge, .doubleLunge, .pushPress, .russianTwist,
             .twoHandSquatPress:
            .intermediate
        case .sideLunge, .bottomsUpClean, .overheadSquat, .overheadReverseLunge,
             .bottomsUpPress, .cleanPushPress, .cleanSquatPress:
            .advanced
        }
    }

    var sequence: FrameSequence {
        switch self {
        case .swing: .swing
        case .squat: .squat
        case .deadlift: .deadlift
        case .press: .press
        case .row: .row
        case .bottomsUpClean: .bottomsUpClean
        case .clean: .clean
        case .singleArmSwing: .singleArmSwing
        case .alternatingSwing: .alternatingSwing
        case .sumoHighPull: .sumoHighPull
        case .goodMorning: .goodMorning
        case .singleArmDeadlift: .singleArmDeadlift
        case .singleLegDeadlift: .singleLegDeadlift
        case .sumoDeadlift: .sumoDeadlift
        case .rackedSquat: .rackedSquat
        case .rackedReverseLunge: .rackedReverseLunge
        case .bobAndWeave: .bobAndWeave
        case .tacticalLunge: .tacticalLunge
        case .doubleLunge: .doubleLunge
        case .sideLunge: .sideLunge
        case .overheadSquat: .overheadSquat
        case .overheadReverseLunge: .overheadReverseLunge
        case .halo: .halo
        case .pushPress: .pushPress
        case .bottomsUpPress: .bottomsUpPress
        case .twoHandCurl: .twoHandCurl
        case .overheadTricepsExtension: .overheadTricepsExtension
        case .slingshot: .slingshot
        case .russianTwist: .russianTwist
        case .twoHandSquatPress: .twoHandSquatPress
        case .cleanPushPress: .cleanPushPress
        case .cleanSquatPress: .cleanSquatPress
        }
    }

    var preview: String {
        switch self {
        case .bottomsUpClean: "03"
        case .clean: "03"
        case .singleArmSwing: "03"
        case .alternatingSwing: "02"
        case .sumoHighPull: "03"
        case .goodMorning: "03"
        case .singleArmDeadlift: "03"
        case .singleLegDeadlift: "03"
        case .sumoDeadlift: "03"
        case .rackedSquat: "03"
        case .rackedReverseLunge: "03"
        case .bobAndWeave: "02"
        case .tacticalLunge: "03"
        case .doubleLunge: "02"
        case .sideLunge: "03"
        case .overheadSquat: "03"
        case .overheadReverseLunge: "03"
        case .halo: "02"
        case .pushPress: "03"
        case .bottomsUpPress: "03"
        case .twoHandCurl: "03"
        case .overheadTricepsExtension: "02"
        case .slingshot: "04"
        case .russianTwist: "01"
        case .twoHandSquatPress: "04"
        case .cleanPushPress: "04"
        case .cleanSquatPress: "03"
        default: "end"
        }
    }

    var title: String {
        switch self {
        case .swing: "Kettlebell swing"
        case .squat: "Goblet squat"
        case .deadlift: "Romanian deadlift"
        case .press: "Kettlebell overhead press"
        case .row: "Kettlebell row"
        case .bottomsUpClean: "exercise.bottomsUpClean.title"
        case .clean: "exercise.clean.title"
        case .singleArmSwing: "exercise.singleArmSwing.title"
        case .alternatingSwing: "exercise.alternatingSwing.title"
        case .sumoHighPull: "exercise.sumoHighPull.title"
        case .goodMorning: "exercise.goodMorning.title"
        case .singleArmDeadlift: "exercise.singleArmDeadlift.title"
        case .singleLegDeadlift: "exercise.singleLegDeadlift.title"
        case .sumoDeadlift: "exercise.sumoDeadlift.title"
        case .rackedSquat: "exercise.rackedSquat.title"
        case .rackedReverseLunge: "exercise.rackedReverseLunge.title"
        case .bobAndWeave: "exercise.bobAndWeave.title"
        case .tacticalLunge: "exercise.tacticalLunge.title"
        case .doubleLunge: "exercise.doubleLunge.title"
        case .sideLunge: "exercise.sideLunge.title"
        case .overheadSquat: "exercise.overheadSquat.title"
        case .overheadReverseLunge: "exercise.overheadReverseLunge.title"
        case .halo: "exercise.halo.title"
        case .pushPress: "exercise.pushPress.title"
        case .bottomsUpPress: "exercise.bottomsUpPress.title"
        case .twoHandCurl: "exercise.twoHandCurl.title"
        case .overheadTricepsExtension: "exercise.overheadTricepsExtension.title"
        case .slingshot: "exercise.slingshot.title"
        case .russianTwist: "exercise.russianTwist.title"
        case .twoHandSquatPress: "exercise.twoHandSquatPress.title"
        case .cleanPushPress: "exercise.cleanPushPress.title"
        case .cleanSquatPress: "exercise.cleanSquatPress.title"
        }
    }

    var subtitle: String {
        switch self {
        case .press: "One-handed"
        case .row: "One-handed · Bent over"
        case .bottomsUpClean: "exercise.bottomsUpClean.subtitle"
        case .clean: "exercise.clean.subtitle"
        case .singleArmSwing: "exercise.singleArmSwing.subtitle"
        case .alternatingSwing: "exercise.alternatingSwing.subtitle"
        case .sumoHighPull: "exercise.sumoHighPull.subtitle"
        case .goodMorning: "exercise.goodMorning.subtitle"
        case .singleArmDeadlift: "exercise.singleArmDeadlift.subtitle"
        case .singleLegDeadlift: "exercise.singleLegDeadlift.subtitle"
        case .sumoDeadlift: "exercise.sumoDeadlift.subtitle"
        case .rackedSquat: "exercise.rackedSquat.subtitle"
        case .rackedReverseLunge: "exercise.rackedReverseLunge.subtitle"
        case .bobAndWeave: "exercise.bobAndWeave.subtitle"
        case .tacticalLunge: "exercise.tacticalLunge.subtitle"
        case .doubleLunge: "exercise.doubleLunge.subtitle"
        case .sideLunge: "exercise.sideLunge.subtitle"
        case .overheadSquat: "exercise.overheadSquat.subtitle"
        case .overheadReverseLunge: "exercise.overheadReverseLunge.subtitle"
        case .halo: "exercise.halo.subtitle"
        case .pushPress: "exercise.pushPress.subtitle"
        case .bottomsUpPress: "exercise.bottomsUpPress.subtitle"
        case .twoHandCurl: "exercise.twoHandCurl.subtitle"
        case .overheadTricepsExtension: "exercise.overheadTricepsExtension.subtitle"
        case .slingshot: "exercise.slingshot.subtitle"
        case .russianTwist: "exercise.russianTwist.subtitle"
        case .twoHandSquatPress: "exercise.twoHandSquatPress.subtitle"
        case .cleanPushPress: "exercise.cleanPushPress.subtitle"
        case .cleanSquatPress: "exercise.cleanSquatPress.subtitle"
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
        case .bottomsUpClean: "exercise.bottomsUpClean.summary"
        case .clean: "exercise.clean.summary"
        case .singleArmSwing: "exercise.singleArmSwing.summary"
        case .alternatingSwing: "exercise.alternatingSwing.summary"
        case .sumoHighPull: "exercise.sumoHighPull.summary"
        case .goodMorning: "exercise.goodMorning.summary"
        case .singleArmDeadlift: "exercise.singleArmDeadlift.summary"
        case .singleLegDeadlift: "exercise.singleLegDeadlift.summary"
        case .sumoDeadlift: "exercise.sumoDeadlift.summary"
        case .rackedSquat: "exercise.rackedSquat.summary"
        case .rackedReverseLunge: "exercise.rackedReverseLunge.summary"
        case .bobAndWeave: "exercise.bobAndWeave.summary"
        case .tacticalLunge: "exercise.tacticalLunge.summary"
        case .doubleLunge: "exercise.doubleLunge.summary"
        case .sideLunge: "exercise.sideLunge.summary"
        case .overheadSquat: "exercise.overheadSquat.summary"
        case .overheadReverseLunge: "exercise.overheadReverseLunge.summary"
        case .halo: "exercise.halo.summary"
        case .pushPress: "exercise.pushPress.summary"
        case .bottomsUpPress: "exercise.bottomsUpPress.summary"
        case .twoHandCurl: "exercise.twoHandCurl.summary"
        case .overheadTricepsExtension: "exercise.overheadTricepsExtension.summary"
        case .slingshot: "exercise.slingshot.summary"
        case .russianTwist: "exercise.russianTwist.summary"
        case .twoHandSquatPress: "exercise.twoHandSquatPress.summary"
        case .cleanPushPress: "exercise.cleanPushPress.summary"
        case .cleanSquatPress: "exercise.cleanSquatPress.summary"
        }
    }

    var technique: String {
        switch self {
        case .swing: ""
        case .squat: "Hold the bell close to your chest with both hands. Bend your knees and hips, keeping your feet planted and knees in line with your toes. Descend only as far as you can control, then stand tall."
        case .deadlift: "Stand with the bell in both hands in front of your thighs. Keep a slight knee bend and push the hips back with a neutral spine. Lower within your comfortable range, then extend the hips to stand."
        case .press: "Hold the bell at one shoulder with a neutral wrist. Brace your torso and press overhead without pushing with the legs or arching the lower back. Lower under control and repeat on the other side."
        case .row: "Stand with slightly bent knees and hinge at your hips. Grip the bell with one hand, keep your spine neutral and pull toward your hip without twisting. Lower the bell to the floor under control and repeat on the other side."
        case .bottomsUpClean: "exercise.bottomsUpClean.technique"
        case .clean: "exercise.clean.technique"
        case .singleArmSwing: "exercise.singleArmSwing.technique"
        case .alternatingSwing: "exercise.alternatingSwing.technique"
        case .sumoHighPull: "exercise.sumoHighPull.technique"
        case .goodMorning: "exercise.goodMorning.technique"
        case .singleArmDeadlift: "exercise.singleArmDeadlift.technique"
        case .singleLegDeadlift: "exercise.singleLegDeadlift.technique"
        case .sumoDeadlift: "exercise.sumoDeadlift.technique"
        case .rackedSquat: "exercise.rackedSquat.technique"
        case .rackedReverseLunge: "exercise.rackedReverseLunge.technique"
        case .bobAndWeave: "exercise.bobAndWeave.technique"
        case .tacticalLunge: "exercise.tacticalLunge.technique"
        case .doubleLunge: "exercise.doubleLunge.technique"
        case .sideLunge: "exercise.sideLunge.technique"
        case .overheadSquat: "exercise.overheadSquat.technique"
        case .overheadReverseLunge: "exercise.overheadReverseLunge.technique"
        case .halo: "exercise.halo.technique"
        case .pushPress: "exercise.pushPress.technique"
        case .bottomsUpPress: "exercise.bottomsUpPress.technique"
        case .twoHandCurl: "exercise.twoHandCurl.technique"
        case .overheadTricepsExtension: "exercise.overheadTricepsExtension.technique"
        case .slingshot: "exercise.slingshot.technique"
        case .russianTwist: "exercise.russianTwist.technique"
        case .twoHandSquatPress: "exercise.twoHandSquatPress.technique"
        case .cleanPushPress: "exercise.cleanPushPress.technique"
        case .cleanSquatPress: "exercise.cleanSquatPress.technique"
        }
    }

    var artworkCredit: String { "Original generated exercise illustrations" }

    var artworkURL: URL? { nil }

    var techniqueReferenceTitle: String {
        switch self {
        case .swing, .squat, .deadlift, .press, .row: "Technique reference: American Council on Exercise"
        default: "Technique reference"
        }
    }

    var techniqueURL: URL {
        switch self {
        case .swing: URL(string: "https://www.acefitness.org/continuing-education/certified/january-2025/8788/the-ace-do-it-better-series-the-two-handed-kettlebell-swing/")!
        case .squat: URL(string: "https://www.acefitness.org/resources/pros/expert-articles/5269/how-to-get-started-with-kettlebells/")!
        case .deadlift: URL(string: "https://www.acefitness.org/resources/pros/expert-articles/7963/what-is-the-difference-between-romanian-deadlift-vs-deadlift/")!
        case .press: URL(string: "https://www.acefitness.org/resources/everyone/exercise-library/395/single-arm-overhead-press/")!
        case .row: URL(string: "https://www.acefitness.org/continuing-education/certified/february-2020/7457/nt-loop-an-ace-integrated-fitness-training-model-reg-workout/")!
        case .bottomsUpClean: URL(string: "https://kettlebellsworkouts.com/bottoms-kettlebell-clean/")!
        case .clean: URL(string: "https://kettlebellsworkouts.com/teaching-points-for-the-kettlebell-clean/")!
        case .singleArmSwing: URL(string: "https://kettlebellsworkouts.com/kettlebell-swing-one-hand/")!
        case .alternatingSwing: URL(string: "https://kettlebellsworkouts.com/changing-hands/")!
        case .sumoHighPull: URL(string: "https://mako.fit/exercises/sumo-high-pull-kettlebell/")!
        case .goodMorning: URL(string: "https://kettlebellsworkouts.com/kettlebell-good-morning/")!
        case .singleArmDeadlift: URL(string: "https://kettlebellsworkouts.com/kettlebell-deadlift/")!
        case .singleLegDeadlift: URL(string: "https://kettlebellsworkouts.com/kettlebell-single-leg-deadlift/")!
        case .sumoDeadlift: URL(string: "https://traineatgain.com/kettle-bell-sumo-deadlift-exercise-guide/")!
        case .rackedSquat: URL(string: "https://kettlebellsworkouts.com/teaching-points-for-the-kettlebell-squat/")!
        case .rackedReverseLunge: URL(string: "https://kettlebellsworkouts.com/teaching-points-of-the-kettlebell-lunge/")!
        case .bobAndWeave: URL(string: "https://kettlebellsworkouts.com/20-minute-kettlebell-workout/")!
        case .tacticalLunge: URL(string: "https://kettlebellsworkouts.com/kettlebell-exercises/#section-kettlebell-tactical-lunge")!
        case .doubleLunge: URL(string: "https://kettlebellsworkouts.com/kettlebell-double-lunge/")!
        case .sideLunge: URL(string: "https://kettlebellsworkouts.com/kettlebell-side-lunge/")!
        case .overheadSquat: URL(string: "https://kettlebellsworkouts.com/kettlebell-exercises/#section-kettlebell-overhead-squat")!
        case .overheadReverseLunge: URL(string: "https://kettlebellsworkouts.com/kettlebell-exercises/#section-kettlebell-overhead-reverse-lunge")!
        case .halo: URL(string: "https://kettlebellsworkouts.com/kettlebell-halo/")!
        case .pushPress: URL(string: "https://kettlebellsworkouts.com/kettlebell-push-press/")!
        case .bottomsUpPress: URL(string: "https://kettlebellsworkouts.com/advanced-kettlebell-exercises/")!
        case .twoHandCurl: URL(string: "https://boxlifemagazine.com/kettlebell-upper-body-workout/")!
        case .overheadTricepsExtension: URL(string: "https://yorkfitness.com/blogs/articles/kettlebell-workout-for-beginners")!
        case .slingshot: URL(string: "https://kettlebellsworkouts.com/why-kettlebell-slingshots-plus-workout/")!
        case .russianTwist: URL(string: "https://www.sportaktiv.com/fit-mit-kettlebell-6-uebungen-fuer-ein-effizientes-training-bei-knappem-zeitbudget")!
        case .twoHandSquatPress: URL(string: "https://kettlebellsworkouts.com/kettlebell-two-handed-squat-press/")!
        case .cleanPushPress: URL(string: "https://kettlebellsworkouts.com/kettlebell-exercises/#section-kettlebell-clean-and-push-press")!
        case .cleanSquatPress: URL(string: "https://kettlebellsworkouts.com/kettlebell-clean-squat-and-press/")!
        }
    }
}


/// Editorial groups for the continuous exercise catalog; workout selection
/// continues to use Exercise.allCases and stable exercise identities.
enum ExerciseGroup: String, CaseIterable {
    case swings, hinges, squats, presses, upperBody, core, complex

    var title: String { "exercise.group.\(rawValue)" }

    var exercises: [Exercise] {
        switch self {
        case .swings: [.bottomsUpClean, .swing, .clean, .singleArmSwing, .alternatingSwing]
        case .hinges: [.sumoHighPull, .goodMorning, .singleArmDeadlift, .singleLegDeadlift, .deadlift, .sumoDeadlift]
        case .squats: [.squat, .rackedSquat, .rackedReverseLunge, .bobAndWeave, .tacticalLunge, .doubleLunge, .sideLunge, .overheadSquat, .overheadReverseLunge]
        case .presses: [.halo, .press, .pushPress, .bottomsUpPress]
        case .upperBody: [.row, .twoHandCurl, .overheadTricepsExtension]
        case .core: [.slingshot, .russianTwist]
        case .complex: [.twoHandSquatPress, .cleanPushPress, .cleanSquatPress]
        }
    }
}
