import Foundation

enum WorkoutBlock: Codable, Equatable {
    case exercise(Exercise)
    case rest
}

struct TimedWorkoutBlock: Identifiable, Codable, Equatable {
    let id: UUID
    let block: WorkoutBlock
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
