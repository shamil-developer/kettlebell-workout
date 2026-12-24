import Foundation

@main
struct WorkoutStoreTests {
    @MainActor
    static func main() throws {
        if CommandLine.arguments.count == 3 && CommandLine.arguments[1] == "--reopen-acceptance" {
            let reopened = try WorkoutStore(fileURL: URL(fileURLWithPath: CommandLine.arguments[2])).load()
            precondition(reopened == [acceptanceWorkout()])
            precondition(reopened[0].totalSeconds == 90)
            print("PASS: independent process reopened exact workout IDs, order, and 90-second duration")
            return
        }
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("workout-store-test-\(UUID())")
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        // A legacy file is deliberately ignored, never imported or overwritten.
        let unusedLegacy = directory.appendingPathComponent("workouts.json")
        let legacyBytes = Data("unrelated old storage".utf8)
        try legacyBytes.write(to: unusedLegacy)
        let store = WorkoutStore(fileURL: directory.appendingPathComponent("workouts.store"))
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
        // Classification is a property of exercise identity, not of workout storage.
        precondition(ExerciseDifficulty.allCases.map { difficulty in
            Exercise.allCases.filter { $0.difficulty == difficulty }.count
        } == [11, 14, 7])
        precondition(Exercise.squat.difficulty == .beginner)
        precondition(Exercise.swing.difficulty == .intermediate)
        precondition(Exercise.halo.difficulty == .beginner)
        precondition(Exercise.alternatingSwing.difficulty == .intermediate)
        precondition(Exercise.cleanSquatPress.difficulty == .advanced)
        precondition(Exercise.bottomsUpPress.difficulty == .advanced)
        precondition(Exercise.overheadSquat.difficulty == .advanced)
        precondition(Exercise.sideLunge.difficulty == .advanced)
        precondition(Set(Exercise.allCases.filter { $0.tags.contains(.cardio) }) == Set([
            .swing, .singleArmSwing, .alternatingSwing, .clean, .bobAndWeave,
            .doubleLunge, .twoHandSquatPress, .cleanPushPress, .cleanSquatPress
        ]))
        precondition(Set(ExerciseTag.builtIn.map(\.id)).count == ExerciseTag.builtIn.count)
        precondition(Exercise.allCases.allSatisfy { Set($0.tags).count == $0.tags.count })
        precondition(WorkoutBlock.rest.exercises.isEmpty)
        precondition(Set(Exercise.allCases.map { $0.sequence.folder }) == Set(FrameSequence.catalog.map(\.folder)))
        for item in Exercise.allCases {
            precondition(item.sequence.frames.contains { $0.name == item.preview })
        }
        for lang in ["en", "ru", "de", "es", "fr", "ja", "pt", "zh-Hans"] {
            let localData = try Data(contentsOf: URL(fileURLWithPath: "Resources/\(lang).lproj/Localizable.strings"))
            guard let strings = try PropertyListSerialization.propertyList(from: localData, options: [], format: nil) as? [String: String] else {
                fatalError("Invalid strings for \(lang)")
            }
            for key in ["Delete workout", "Delete workout?", "Permanently delete %@? This cannot be undone.", "Unable to delete workout"] {
                precondition(strings[key]?.isEmpty == false, "Missing \(lang): \(key)")
            }
            for tag in ExerciseTag.builtIn {
                precondition(strings[tag.title]?.isEmpty == false, "Missing \(lang): \(tag.title)")
            }
            for difficulty in ExerciseDifficulty.allCases {
                precondition(strings[difficulty.title]?.isEmpty == false, "Missing \(lang): \(difficulty.title)")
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

        // Update only this workout's records, including stable block IDs, exercise
        // order changes, new blocks, and removal of old blocks.
        let expandedBlock = expandedWorkout.blocks[0]
        let modifiedExpanded = SavedWorkout(id: expandedWorkout.id, name: "Edited expansion",
            description: "New order", blocks: [
                TimedWorkoutBlock(id: expandedBlock.id, block: .combination([.cleanSquatPress, .swing, .swing]), seconds: 45),
                TimedWorkoutBlock(block: .rest, seconds: 15),
                TimedWorkoutBlock(block: .exercise(.row), seconds: 30)
            ])
        try store.update(modifiedExpanded)
        let modifiedRestored = try store.load()
        precondition(modifiedRestored.dropLast() == expandedRestored.dropLast())
        precondition(modifiedRestored.last == modifiedExpanded)
        precondition(modifiedExpanded.totalSeconds == 90)
        let reduced = SavedWorkout(id: modifiedExpanded.id, name: modifiedExpanded.name,
            description: modifiedExpanded.description,
            blocks: [TimedWorkoutBlock(id: expandedBlock.id, block: .exercise(.row), seconds: 20)])
        try store.update(reduced)
        let reducedRestored = try store.load()
        precondition(reducedRestored.dropLast() == modifiedRestored.dropLast())
        precondition(reducedRestored.last == reduced)

        // Duplicate and invalid edits cannot overwrite a training or other data.
        do {
            try store.append(second)
            fatalError("Duplicate workout must not upsert an existing record")
        } catch {
            let unchanged = try store.load()
            precondition(unchanged == reducedRestored)
        }
        let invalid = SavedWorkout(id: reduced.id, name: "Invalid", description: "",
            blocks: [TimedWorkoutBlock(block: .combination([.swing]), seconds: 0)])
        do {
            try store.update(invalid)
            fatalError("Invalid workout must not be stored")
        } catch {
            let unchanged = try store.load()
            precondition(unchanged == reducedRestored)
        }
        // Delete first, middle and last records without changing remaining IDs,
        // order, block contents or durations; the compact positions must reopen.
        var survivors = reducedRestored
        let middle = survivors.remove(at: 1)
        try store.delete(id: middle.id)
        let afterMiddle = try WorkoutStore(fileURL: store.fileURL).load()
        precondition(afterMiddle == survivors)
        do {
            try store.delete(id: middle.id)
            fatalError("A missing workout cannot be deleted twice")
        } catch {
            let unchanged = try store.load()
            precondition(unchanged == survivors)
        }
        let first = survivors.removeFirst()
        try store.delete(id: first.id)
        let afterFirst = try WorkoutStore(fileURL: store.fileURL).load()
        precondition(afterFirst == survivors)
        let last = survivors.removeLast()
        try store.delete(id: last.id)
        let afterLast = try store.load()
        precondition(afterLast == survivors)
        let appendedAgain = SavedWorkout(name: "Append after deletion", description: "",
            blocks: [TimedWorkoutBlock(block: .exercise(.swing), seconds: 10)])
        try store.append(appendedAgain)
        survivors.append(appendedAgain)
        let afterAppend = try WorkoutStore(fileURL: store.fileURL).load()
        precondition(afterAppend == survivors)

        let oldBytesAfter = try Data(contentsOf: unusedLegacy)
        precondition(oldBytesAfter == legacyBytes)
        precondition(FileManager.default.fileExists(atPath: store.fileURL.path))

        // The exact acceptance workout must survive a genuinely new process.
        let acceptanceURL = directory.appendingPathComponent("acceptance.store")
        try WorkoutStore(fileURL: acceptanceURL).append(acceptanceWorkout())
        let reopened = try WorkoutStore(fileURL: acceptanceURL).load()
        precondition(reopened == [acceptanceWorkout()])
        precondition(reopened[0].totalSeconds == 90)
        let verifier = Process()
        verifier.executableURL = URL(fileURLWithPath: CommandLine.arguments[0]).standardizedFileURL
        verifier.arguments = ["--reopen-acceptance", acceptanceURL.path]
        try verifier.run()
        verifier.waitUntilExit()
        precondition(verifier.terminationStatus == 0, "Store must reopen in another process")
        print("PASS: SwiftData CRUD, isolated edits, combination order and playback, stale-file protection, independent-process persistence")
    }

    private static func acceptanceWorkout() -> SavedWorkout {
        SavedWorkout(id: UUID(uuidString: "00000000-0000-4000-8000-000000000001")!,
            name: "SwiftData acceptance", description: "Test only", blocks: [
            TimedWorkoutBlock(id: UUID(uuidString: "00000000-0000-4000-8000-000000000011")!,
                block: .combination([.swing, .bottomsUpClean, .cleanSquatPress]), seconds: 45),
            TimedWorkoutBlock(id: UUID(uuidString: "00000000-0000-4000-8000-000000000012")!,
                block: .rest, seconds: 15),
            TimedWorkoutBlock(id: UUID(uuidString: "00000000-0000-4000-8000-000000000013")!,
                block: .exercise(.row), seconds: 30)
        ])
    }
}
