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

        let corrupt = Data("invalid JSON".utf8)
        try corrupt.write(to: store.fileURL)
        do {
            try store.append(second)
            fatalError("Corrupt data must not be overwritten")
        } catch {
            let unchanged = try Data(contentsOf: store.fileURL)
            precondition(unchanged == corrupt)
        }
        print("PASS: local workout storage, round trip, append, update and corrupt-data protection")
    }
}
