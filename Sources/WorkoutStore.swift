import Foundation

enum WorkoutBlock: Codable, Equatable {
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

struct TimedWorkoutBlock: Identifiable, Codable, Equatable {
    let id: UUID
    var block: WorkoutBlock
    var seconds: Int

    init(id: UUID = UUID(), block: WorkoutBlock, seconds: Int = 30) {
        self.id = id
        self.block = block
        self.seconds = seconds
    }
}

struct SavedWorkout: Identifiable, Codable, Equatable {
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

struct WorkoutStore {
    let fileURL: URL

    static var local: WorkoutStore {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("dev.shamil.kettlebell-workout", isDirectory: true)
        return WorkoutStore(fileURL: directory.appendingPathComponent("workouts.json"))
    }

    func load() throws -> [SavedWorkout] {
        do {
            let data = try Data(contentsOf: fileURL)
            return try JSONDecoder().decode([SavedWorkout].self, from: data)
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            return []
        }
    }

    func append(_ workout: SavedWorkout) throws {
        var workouts = try load()
        workouts.append(workout)
        try write(workouts)
    }

    func update(_ workout: SavedWorkout) throws {
        var workouts = try load()
        guard let index = workouts.firstIndex(where: { $0.id == workout.id }) else {
            throw CocoaError(.fileNoSuchFile)
        }
        workouts[index] = workout
        try write(workouts)
    }

    private func write(_ workouts: [SavedWorkout]) throws {
        let data = try JSONEncoder().encode(workouts)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: fileURL, options: .atomic)
    }
}
