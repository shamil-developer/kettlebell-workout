import Foundation
import SwiftData

enum WorkoutBlock: Equatable {
    case exercise(Exercise)
    case combination([Exercise])
    case rest

    var exercises: [Exercise] {
        switch self {
        case .exercise(let exercise): [exercise]
        case .combination(let exercises): exercises
        case .rest: []
        }
    }

    func appending(_ exercise: Exercise) -> Self {
        inserting(exercise, at: exercises.count)
    }

    func inserting(_ exercise: Exercise, at index: Int) -> Self {
        var items = exercises
        guard !items.isEmpty, (0...items.count).contains(index) else { return self }
        items.insert(exercise, at: index)
        return .combination(items)
    }

    func removingExercise(at index: Int) -> Self {
        var remaining = exercises
        guard remaining.count > 1, remaining.indices.contains(index) else { return self }
        remaining.remove(at: index)
        return remaining.count == 1 ? .exercise(remaining[0]) : .combination(remaining)
    }

    /// Complete each movement cycle, then visit exercises in forward/reverse
    /// order without repeating the turning points or adding timer intervals.
    func animation(at elapsed: TimeInterval) -> (exercise: Exercise, elapsed: TimeInterval)? {
        let items = exercises
        guard !items.isEmpty else { return nil }
        if items.count == 1 { return (items[0], max(0, elapsed)) }
        let order = items + Array(items.dropFirst().dropLast().reversed())
        let duration = order.reduce(0) { $0 + $1.sequence.durationMilliseconds }
        var offset = Int(max(0, elapsed) * 1000) % duration
        for exercise in order {
            if offset < exercise.sequence.durationMilliseconds {
                return (exercise, Double(offset) / 1000)
            }
            offset -= exercise.sequence.durationMilliseconds
        }
        return (items[0], 0)
    }

    var localizedTitle: String {
        switch self {
        case .rest: NSLocalizedString("Rest", comment: "")
        default: exercises.map { NSLocalizedString($0.title, comment: "") }.joined(separator: " + ")
        }
    }
}

struct TimedWorkoutBlock: Identifiable, Equatable {
    let id: UUID
    var block: WorkoutBlock
    var seconds: Int

    init(id: UUID = UUID(), block: WorkoutBlock, seconds: Int = 30) {
        self.id = id
        self.block = block
        self.seconds = seconds
    }
}

struct SavedWorkout: Identifiable, Equatable {
    let id: UUID
    let name: String
    let description: String
    let blocks: [TimedWorkoutBlock]

    init(id: UUID = UUID(), name: String, description: String, blocks: [TimedWorkoutBlock]) {
        self.id = id
        self.name = name
        self.description = description
        self.blocks = blocks
    }

    var totalSeconds: Int { blocks.reduce(0) { $0 + $1.seconds } }

    var formattedDuration: String {
        String(format: "%02d:%02d", totalSeconds / 60, totalSeconds % 60)
    }
}


@Model
private final class StoredWorkout {
    @Attribute(.unique) var id: UUID
    var name: String
    var details: String
    var position: Int
    @Relationship(deleteRule: .cascade, inverse: \StoredBlock.workout)
    var blocks: [StoredBlock] = []

    init(id: UUID, name: String, details: String, position: Int) {
        self.id = id
        self.name = name
        self.details = details
        self.position = position
    }
}

@Model
private final class StoredBlock {
    var id: UUID
    var position: Int
    var seconds: Int
    var kind: String
    var workout: StoredWorkout?
    @Relationship(deleteRule: .cascade, inverse: \StoredExercise.block)
    var exercises: [StoredExercise] = []

    init(id: UUID, position: Int, seconds: Int, kind: String) {
        self.id = id
        self.position = position
        self.seconds = seconds
        self.kind = kind
    }
}

@Model
private final class StoredExercise {
    var position: Int
    var exerciseID: String
    var block: StoredBlock?

    init(position: Int, exerciseID: String) {
        self.position = position
        self.exerciseID = exerciseID
    }
}

private enum WorkoutStoreError: Error {
    case duplicateWorkout
    case invalidWorkout
    case invalidStoredData
}

/// A fresh local SwiftData store; value types remain drafts and playback snapshots.
/// Only the selected workout is mutated on save.
@MainActor
final class WorkoutStore {
    let fileURL: URL
    private var container: ModelContainer?

    static let local: WorkoutStore = {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("dev.shamil.kettlebell-workout", isDirectory: true)
        return WorkoutStore(fileURL: directory.appendingPathComponent("workouts.store"))
    }()

    init(fileURL: URL) { self.fileURL = fileURL }

    func load() throws -> [SavedWorkout] {
        let context = try makeContext()
        let records = try context.fetch(FetchDescriptor<StoredWorkout>(sortBy: [SortDescriptor(\.position)]))
        guard records.map(\.position) == Array(records.indices) else {
            throw WorkoutStoreError.invalidStoredData
        }
        return try records.map { try snapshot($0) }
    }

    func append(_ workout: SavedWorkout) throws {
        try validate(workout)
        try write { context in
            guard try record(id: workout.id, in: context) == nil else {
                throw WorkoutStoreError.duplicateWorkout
            }
            var latest = FetchDescriptor<StoredWorkout>(sortBy: [SortDescriptor(\.position, order: .reverse)])
            latest.fetchLimit = 1
            let nextPosition = (try context.fetch(latest).first?.position ?? -1) + 1
            let stored = StoredWorkout(id: workout.id, name: workout.name,
                                       details: workout.description, position: nextPosition)
            context.insert(stored)
            try apply(workout, to: stored, in: context)
        }
    }

    func update(_ workout: SavedWorkout) throws {
        try validate(workout)
        try write { context in
            guard let stored = try record(id: workout.id, in: context) else {
                throw CocoaError(.fileNoSuchFile)
            }
            try apply(workout, to: stored, in: context)
        }
    }

    func delete(id: UUID) throws {
        try write { context in
            guard let stored = try record(id: id, in: context) else {
                throw CocoaError(.fileNoSuchFile)
            }
            let removedPosition = stored.position
            let following = FetchDescriptor<StoredWorkout>(
                predicate: #Predicate { $0.position > removedPosition }
            )
            for workout in try context.fetch(following) {
                workout.position -= 1
            }
            context.delete(stored)
        }
    }

    private func makeContext() throws -> ModelContext {
        if container == nil {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(),
                                                    withIntermediateDirectories: true)
            let schema = Schema([StoredWorkout.self, StoredBlock.self, StoredExercise.self])
            let configuration = ModelConfiguration("Workouts", schema: schema,
                                                    url: fileURL, cloudKitDatabase: .none)
            container = try ModelContainer(for: schema, configurations: [configuration])
        }
        guard let container else { throw WorkoutStoreError.invalidStoredData }
        let context = ModelContext(container)
        context.autosaveEnabled = false
        return context
    }

    private func write(_ changes: (ModelContext) throws -> Void) throws {
        let context = try makeContext()
        do {
            try changes(context)
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    private func record(id: UUID, in context: ModelContext) throws -> StoredWorkout? {
        var descriptor = FetchDescriptor<StoredWorkout>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 2
        let records = try context.fetch(descriptor)
        guard records.count <= 1 else { throw WorkoutStoreError.invalidStoredData }
        return records.first
    }

    private func validate(_ workout: SavedWorkout) throws {
        guard Set(workout.blocks.map(\.id)).count == workout.blocks.count,
              workout.blocks.allSatisfy({ $0.seconds > 0 }) else {
            throw WorkoutStoreError.invalidWorkout
        }
        for block in workout.blocks {
            if case .combination(let exercises) = block.block, exercises.count < 2 {
                throw WorkoutStoreError.invalidWorkout
            }
        }
    }

    private func apply(_ workout: SavedWorkout, to record: StoredWorkout, in context: ModelContext) throws {
        record.name = workout.name
        record.details = workout.description

        let existing = record.blocks
        guard Set(existing.map(\.id)).count == existing.count else {
            throw WorkoutStoreError.invalidStoredData
        }
        let byID = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
        var reordered: [StoredBlock] = []
        for (position, draft) in workout.blocks.enumerated() {
            let kind: String
            switch draft.block {
            case .rest: kind = "rest"
            case .exercise: kind = "exercise"
            case .combination: kind = "combination"
            }

            let block: StoredBlock
            if let saved = byID[draft.id] {
                block = saved
            } else {
                block = StoredBlock(id: draft.id, position: position, seconds: draft.seconds, kind: kind)
                context.insert(block)
            }
            block.position = position
            block.seconds = draft.seconds
            block.kind = kind
            applyExercises(draft.block.exercises, to: block, in: context)
            reordered.append(block)
        }

        let retained = Set(workout.blocks.map(\.id))
        record.blocks = reordered
        for block in existing where !retained.contains(block.id) {
            context.delete(block)
        }
    }

    private func applyExercises(_ exercises: [Exercise], to block: StoredBlock, in context: ModelContext) {
        let old = block.exercises.sorted { $0.position < $1.position }
        var reordered: [StoredExercise] = []
        for (position, exercise) in exercises.enumerated() {
            let item: StoredExercise
            if position < old.count {
                item = old[position]
                item.exerciseID = exercise.rawValue
                item.position = position
            } else {
                item = StoredExercise(position: position, exerciseID: exercise.rawValue)
                context.insert(item)
            }
            reordered.append(item)
        }
        block.exercises = reordered
        for item in old.dropFirst(exercises.count) {
            context.delete(item)
        }
    }

    private func snapshot(_ record: StoredWorkout) throws -> SavedWorkout {
        let blocks = record.blocks.sorted { $0.position < $1.position }
        guard blocks.map(\.position) == Array(blocks.indices) else {
            throw WorkoutStoreError.invalidStoredData
        }
        let items = try blocks.map { block -> TimedWorkoutBlock in
            let steps = block.exercises.sorted { $0.position < $1.position }
            guard steps.map(\.position) == Array(steps.indices), block.seconds > 0 else {
                throw WorkoutStoreError.invalidStoredData
            }
            let exercises = try steps.map { step -> Exercise in
                guard let exercise = Exercise(rawValue: step.exerciseID) else {
                    throw WorkoutStoreError.invalidStoredData
                }
                return exercise
            }
            let movement: WorkoutBlock
            switch block.kind {
            case "rest" where exercises.isEmpty: movement = .rest
            case "exercise" where exercises.count == 1: movement = .exercise(exercises[0])
            case "combination" where exercises.count > 1: movement = .combination(exercises)
            default: throw WorkoutStoreError.invalidStoredData
            }
            return TimedWorkoutBlock(id: block.id, block: movement, seconds: block.seconds)
        }
        return SavedWorkout(id: record.id, name: record.name,
                            description: record.details, blocks: items)
    }
}
