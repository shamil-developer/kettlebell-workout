import Foundation

@main
struct WorkoutStoreTests {
    static func main() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("workout-store-test-\(UUID())")
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = WorkoutStore(fileURL: directory.appendingPathComponent("workouts.json"))
        let empty = try store.load()
        precondition(empty.isEmpty, "A new store must be empty")

        let exercise = TimedWorkoutBlock(block: .exercise(.swing), seconds: 30)
        let rest = TimedWorkoutBlock(block: .rest, seconds: 15)
        let workout = SavedWorkout(name: "Round trip", description: "Test only", blocks: [exercise, rest])
        try store.append(workout)
        let restored = try WorkoutStore(fileURL: store.fileURL).load()
        precondition(restored.count == 1)
        precondition(restored[0].id == workout.id && restored[0].name == workout.name && restored[0].description == workout.description)
        precondition(restored[0].blocks.map(\.id) == [exercise.id, rest.id])
        precondition(restored[0].blocks.map(\.seconds) == [30, 15])
        guard case .exercise(.swing) = restored[0].blocks[0].block,
              case .rest = restored[0].blocks[1].block else { fatalError("Block types changed") }
        precondition(restored[0].totalSeconds == 45 && restored[0].formattedDuration == "00:45")

        let second = SavedWorkout(name: "Second", description: "", blocks: [TimedWorkoutBlock(block: .exercise(.squat), seconds: 75)])
        try store.append(second)
        let both = try store.load()
        precondition(both.map(\.id) == [workout.id, second.id], "Append must preserve previous workouts")

        let revised = SavedWorkout(id: workout.id, name: "Edited", description: "Changed", blocks: [rest, TimedWorkoutBlock(id: exercise.id, block: .exercise(.swing), seconds: 40)])
        try store.update(revised)
        let updated = try store.load()
        precondition(updated == [revised, second], "Update must preserve identity, order and unrelated workouts")
        do {
            try store.update(SavedWorkout(name: "Unknown", description: "", blocks: []))
            fatalError("Unknown workout must not be created by update")
        } catch {
            let unchanged = try store.load()
            precondition(unchanged == updated)
        }

        let combination = WorkoutBlock.exercise(.swing).appending(.squat).appending(.press)
        precondition(combination.exercises == [.swing, .squat, .press])
        precondition(combination.inserting(.row, at: 0).exercises == [.row, .swing, .squat, .press])
        precondition(combination.inserting(.row, at: 1).exercises == [.swing, .row, .squat, .press])
        precondition(combination.inserting(.row, at: 3).exercises == [.swing, .squat, .press, .row])
        precondition(combination.inserting(.row, at: 4) == combination)
        precondition(combination.removingExercise(at: 1).exercises == [.swing, .press])
        precondition(combination.removingExercise(at: 2).removingExercise(at: 1) == .exercise(.swing))
        precondition(WorkoutBlock.rest.appending(.press) == .rest)
        precondition(WorkoutBlock.exercise(.swing).removingExercise(at: 0) == .exercise(.swing))
        let linked = TimedWorkoutBlock(block: combination, seconds: 45)
        let joined = SavedWorkout(name: "Combined", description: "", blocks: [linked, rest])
        try store.append(joined)
        let withCombination = try store.load()
        precondition(withCombination.last == joined && joined.totalSeconds == 60)
        let order: [Exercise] = [.swing, .squat, .press, .squat, .swing]
        var start = 0.0
        for exercise in order {
            precondition(combination.animation(at: start + 0.001)?.exercise == exercise)
            start += Double(exercise.sequence.durationMilliseconds) / 1000
        }
        precondition(WorkoutBlock.rest.animation(at: 2) == nil)
        precondition(WorkoutBlock.exercise(.swing).animation(at: 8)?.elapsed == 8)


        // The entire catalog must survive saved-workout round trips without
        // changing the stable identities of the original five exercises.
        precondition(Array(Exercise.allCases.prefix(5)).map(\.rawValue) == ["swing", "squat", "deadlift", "press", "row"])
        precondition(Exercise.allCases.count == FrameSequence.catalog.count)
        let groupedExercises = ExerciseGroup.allCases.flatMap(\.exercises)
        precondition(ExerciseGroup.allCases.count == 7)
        precondition(groupedExercises.count == Exercise.allCases.count)
        precondition(Set(groupedExercises).count == groupedExercises.count)
        precondition(Set(groupedExercises) == Set(Exercise.allCases))
        precondition(ExerciseGroup.allCases.map { $0.exercises.count } == [5, 6, 9, 4, 3, 2, 3])
        precondition(Set(Exercise.allCases.map { $0.sequence.folder }) == Set(FrameSequence.catalog.map(\.folder)))
        for item in Exercise.allCases {
            precondition(item.sequence.frames.contains { $0.name == item.preview })
        }
        let legacyExercise = try JSONDecoder().decode(WorkoutBlock.self, from: Data(#"{"exercise":{"_0":"swing"}}"#.utf8))
        let legacyRest = try JSONDecoder().decode(WorkoutBlock.self, from: Data(#"{"rest":{}}"#.utf8))
        precondition(legacyExercise == .exercise(.swing) && legacyRest == .rest)
        for lang in ["en", "ru", "de", "es", "fr", "ja", "pt", "zh-Hans"] {
            let localData = try Data(contentsOf: URL(fileURLWithPath: "Resources/\(lang).lproj/Localizable.strings"))
            guard let strings = try PropertyListSerialization.propertyList(from: localData, options: [], format: nil) as? [String: String] else {
                fatalError("Invalid strings for \(lang)")
            }
            for group in ExerciseGroup.allCases {
                precondition(strings[group.title]?.isEmpty == false, "Missing \(lang): \(group.title)")
            }
            for item in Exercise.allCases.dropFirst(5) {
                for key in [item.title, item.subtitle, item.summary, item.technique, item.techniqueReferenceTitle] {
                    precondition(strings[key]?.isEmpty == false, "Missing \(lang): \(key)")
                }
            }
        }
        let fullCatalog = SavedWorkout(name: "All exercises", description: "", blocks:
            Exercise.allCases.map { TimedWorkoutBlock(block: .exercise($0), seconds: 15) })
        try store.append(fullCatalog)
        let fullCatalogRestored = try store.load()
        precondition(fullCatalogRestored.last == fullCatalog)
        let expandedCombination = WorkoutBlock.combination([.swing, .bottomsUpClean, .cleanSquatPress])
        let expandedWorkout = SavedWorkout(name: "Expanded combination", description: "", blocks:
            [TimedWorkoutBlock(block: expandedCombination, seconds: 20)])
        try store.append(expandedWorkout)
        let expandedRestored = try store.load()
        precondition(expandedRestored.last == expandedWorkout)
        let firstNewStarts = Double(Exercise.swing.sequence.durationMilliseconds) / 1000
        precondition(expandedCombination.animation(at: firstNewStarts + 0.001)?.exercise == .bottomsUpClean)

        let corrupt = Data("invalid JSON".utf8)
        try corrupt.write(to: store.fileURL)
        do {
            try store.append(second)
            fatalError("Corrupt data must not be overwritten")
        } catch {
            let unchanged = try Data(contentsOf: store.fileURL)
            precondition(unchanged == corrupt)
        }
        print("PASS: local workout storage, round trip, append, update, combination order and playback, corrupt-data protection")
    }
}
