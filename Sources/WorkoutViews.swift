import SwiftUI
import AppKit

struct WorkoutsView: View {
    @Environment(\.colorScheme) private var scheme
    let openWorkout: () -> Void
    let openCatalog: () -> Void
    let editWorkout: (SavedWorkout) -> Void
    let startWorkout: (SavedWorkout) -> Void
    @WorkoutState private var workouts: [SavedWorkout] = []
    @WorkoutState private var loadFailed = false
    @WorkoutState private var deleteCandidate: SavedWorkout? = nil
    @WorkoutState private var confirmDelete = false
    @WorkoutState private var deleteFailed = false
    private var c: CatalogColors { CatalogColors(dark: scheme == .dark) }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Button(action: openWorkout) {
                    Label("Create", systemImage: "plus")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Palette.color(0x191919))
                        .padding(.horizontal, 18)
                        .frame(height: 38)
                        .background(c.accent, in: RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)
                Button(action: openCatalog) {
                    Label("Exercises", systemImage: "figure.strengthtraining.functional")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(c.ink)
                        .padding(.horizontal, 18)
                        .frame(height: 38)
                        .background(c.panel, in: RoundedRectangle(cornerRadius: 6))
                        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(c.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 18)
            Rectangle().fill(c.line).frame(height: 1).accessibilityHidden(true)

            if loadFailed {
                Text("Unable to load workouts")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(c.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if workouts.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "list.bullet.clipboard")
                        .font(.system(size: 36, weight: .light))
                        .foregroundStyle(c.secondary)
                        .accessibilityHidden(true)
                    Text("No workouts yet")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(c.ink)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(workouts) { workout in
                            HStack(spacing: 8) {
                                Button { editWorkout(workout) } label: {
                                    Image(systemName: "pencil")
                                        .font(.system(size: 21, weight: .medium))
                                        .foregroundStyle(c.ink)
                                        .frame(width: 54)
                                        .frame(maxHeight: .infinity)
                                        .background(c.panel, in: RoundedRectangle(cornerRadius: 6))
                                        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(c.line, lineWidth: 1))
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Edit workout")
                                .help("Edit workout")
                                HStack(spacing: 16) {
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text(workout.name)
                                            .font(.system(size: 17, weight: .semibold))
                                            .foregroundStyle(c.ink)
                                        if !workout.description.isEmpty {
                                            Text(workout.description)
                                                .font(.system(size: 13))
                                                .foregroundStyle(c.secondary)
                                                .lineLimit(2)
                                        }
                                    }
                                    Spacer(minLength: 12)
                                    VStack(alignment: .trailing, spacing: 4) {
                                        Text("Total duration")
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundStyle(c.secondary)
                                        Text(workout.formattedDuration)
                                            .font(.system(size: 17, weight: .medium))
                                            .monospacedDigit()
                                            .foregroundStyle(c.ink)
                                    }
                                }
                                .padding(16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(c.panel, in: RoundedRectangle(cornerRadius: 6))
                                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(c.line, lineWidth: 1))
                                Button { startWorkout(workout) } label: {
                                    Image(systemName: "play.fill")
                                        .font(.system(size: 21, weight: .medium))
                                        .foregroundStyle(Palette.color(0x191919))
                                        .frame(width: 54)
                                        .frame(maxHeight: .infinity)
                                        .background(c.accent, in: RoundedRectangle(cornerRadius: 6))
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Start workout")
                                .help("Start workout")
                                Button(role: .destructive) {
                                    deleteCandidate = workout
                                    confirmDelete = true
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.system(size: 17, weight: .medium))
                                        .foregroundStyle(Palette.color(c.dark ? 0xEE7777 : 0xB83A3A))
                                        .frame(width: 42)
                                        .frame(maxHeight: .infinity)
                                        .background(c.panel, in: RoundedRectangle(cornerRadius: 6))
                                        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(c.line, lineWidth: 1))
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Delete workout")
                                .help("Delete workout")
                            }
                            .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(28)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(c.canvas)
        .onAppear {
            do {
                workouts = try WorkoutStore.local.load()
                loadFailed = false
            } catch {
                loadFailed = true
            }
        }
        .alert("Delete workout?", isPresented: $confirmDelete, presenting: deleteCandidate) { workout in
            Button("Cancel", role: .cancel) { deleteCandidate = nil }
            Button("Delete workout", role: .destructive) {
                delete(workout)
            }
        } message: { workout in
            Text("Permanently delete \(workout.name)? This cannot be undone.")
        }
        .alert("Unable to delete workout", isPresented: $deleteFailed) {
            Button("OK", role: .cancel) {}
        }
    }

    private func delete(_ workout: SavedWorkout) {
        defer { deleteCandidate = nil }
        do {
            try WorkoutStore.local.delete(id: workout.id)
            workouts.removeAll { $0.id == workout.id }
        } catch {
            deleteFailed = true
        }
    }
}

private typealias WorkoutState<Value> = SwiftUI.State<Value>

private extension WorkoutBlock {

    var title: String { localizedTitle }

}

struct NewWorkoutView: View {
    @WorkoutState private var step = 1
    @WorkoutState private var name = ""
    @WorkoutState private var description = ""
    @WorkoutState private var blocks: [TimedWorkoutBlock] = []
    @WorkoutState private var saveFailed = false
    @Environment(\.colorScheme) private var scheme
    let goBack: () -> Void
    private let editingID: UUID?

    init(workout: SavedWorkout? = nil, goBack: @escaping () -> Void) {
        self.goBack = goBack
        editingID = workout?.id
        _name = WorkoutState(initialValue: workout?.name ?? "")
        _description = WorkoutState(initialValue: workout?.description ?? "")
        _blocks = WorkoutState(initialValue: workout?.blocks ?? [])
    }

    private var c: CatalogColors { CatalogColors(dark: scheme == .dark) }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(LocalizedStringKey(editingID == nil ? "New workout" : "Edit workout"))
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(c.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 18)
            Rectangle().fill(c.line).frame(height: 1).accessibilityHidden(true)
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if step == 1 {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Name")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(c.ink)
                        TextField("", text: $name)
                            .textFieldStyle(.plain)
                            .font(.system(size: 15))
                            .padding(.horizontal, 12)
                            .frame(height: 42)
                            .background(c.panel, in: RoundedRectangle(cornerRadius: 5))
                            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(c.line, lineWidth: 1))
                            .accessibilityLabel("Name")
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description (optional)")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(c.ink)
                        TextEditor(text: $description)
                            .font(.system(size: 14))
                            .scrollContentBackground(.hidden)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 9)
                            .frame(minHeight: 112)
                            .background(c.panel, in: RoundedRectangle(cornerRadius: 5))
                            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(c.line, lineWidth: 1))
                            .accessibilityLabel("Description (optional)")
                    }
                    } else if step == 2 {
                        SequenceBuilderView(blocks: blocks, insert: { block, index in
                            blocks.insert(TimedWorkoutBlock(block: block), at: index)
                        }, move: moveBlock, remove: { id in
                            blocks.removeAll { $0.id == id }
                        }, updateDuration: { id, seconds in
                            if let index = blocks.firstIndex(where: { $0.id == id }) { blocks[index].seconds = seconds }
                        }, insertExercise: { id, exercise, position in
                            if let index = blocks.firstIndex(where: { $0.id == id }) {
                                blocks[index].block = blocks[index].block.inserting(exercise, at: position)
                            }
                        }, removeExercise: { id, exerciseIndex in
                            if let index = blocks.firstIndex(where: { $0.id == id }) {
                                blocks[index].block = blocks[index].block.removingExercise(at: exerciseIndex)
                            }
                        }, colors: c)
                    } else {
                        WorkoutReviewView(name: name, description: description, blocks: blocks, colors: c)
                    }
                }
                .frame(maxWidth: step == 1 ? 460 : 660, alignment: .leading)
                .padding(.horizontal, 28)
                .padding(.top, 36)
                .padding(.bottom, 28)
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .id(step)
            navigationBar
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(c.canvas)
        .alert("Unable to save workout", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("The workout was not saved. Your draft is still open.")
        }
    }

    private var navigationBar: some View {
        VStack(spacing: 0) {
            Rectangle().fill(c.line).frame(height: 1).accessibilityHidden(true)
            HStack(spacing: 12) {
                Button {
                    if step == 1 { goBack() } else { step -= 1 }
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: step == 1 ? "xmark" : "chevron.left")
                            .font(.system(size: 11, weight: .semibold))
                            .accessibilityHidden(true)
                        Text(LocalizedStringKey(step == 1 ? "Exit" : "Back"))
                            .font(.system(size: 13, weight: .medium))
                    }
                    .foregroundStyle(c.ink)
                    .padding(.horizontal, 12)
                    .frame(height: 32)
                    .background(c.panel, in: RoundedRectangle(cornerRadius: 5))
                    .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(c.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .keyboardShortcut(.cancelAction)
                .frame(width: 120, alignment: .leading)

                Spacer(minLength: 4)
                VStack(spacing: 7) {
                    Text(LocalizedStringKey(step == 1 ? "Step 1 of 3" : step == 2 ? "Step 2 of 3" : "Step 3 of 3"))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(c.secondary)
                    HStack(spacing: 4) {
                        ForEach(0..<3, id: \.self) { index in
                            Capsule()
                                .fill(index < step ? c.accent : c.line)
                                .frame(height: 4)
                        }
                    }
                    .accessibilityHidden(true)
                }
                .frame(width: 128)
                Spacer(minLength: 4)

                Button {
                    if step < 3 { step += 1 } else { saveWorkout() }
                } label: {
                    HStack(spacing: 8) {
                        Text(LocalizedStringKey(step == 3 ? "Save" : "Next"))
                            .font(.system(size: 13, weight: .semibold))
                        if step < 3 {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 11, weight: .semibold))
                                .accessibilityHidden(true)
                        }
                    }
                }
                .buttonStyle(WorkoutNextButtonStyle(colors: c))
                .disabled((step == 1 && name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) || (step >= 2 && blocks.isEmpty))
                .frame(width: 120, alignment: .trailing)
            }
            .frame(maxWidth: 508)
            .padding(.horizontal, 28)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
        }
        .background(c.canvas)
    }

    private func saveWorkout() {
        let workout = SavedWorkout(
            id: editingID ?? UUID(),
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            description: description.trimmingCharacters(in: .whitespacesAndNewlines),
            blocks: blocks
        )
        do {
            if editingID == nil {
                try WorkoutStore.local.append(workout)
            } else {
                try WorkoutStore.local.update(workout)
            }
            goBack()
        } catch {
            saveFailed = true
        }
    }

    private func moveBlock(_ index: Int, to destination: Int) {
        guard blocks.indices.contains(index), blocks.indices.contains(destination) else { return }
        blocks.swapAt(index, destination)
    }
}


private struct WorkoutReviewView: View {
    let name: String
    let description: String
    let blocks: [TimedWorkoutBlock]
    let colors: CatalogColors

    private var total: Int { blocks.reduce(0) { $0 + $1.seconds } }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Name")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(colors.secondary)
                    Text(name)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(colors.ink)
                        .accessibilityAddTraits(.isHeader)
                    if !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(description)
                            .font(.system(size: 14))
                            .foregroundStyle(colors.secondary)
                    }
                }
                Spacer(minLength: 12)
                VStack(alignment: .trailing, spacing: 8) {
                    Text("Total duration")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(colors.secondary)
                    Text(String(format: "%02d:%02d", total / 60, total % 60))
                        .font(.system(size: 20, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(colors.ink)
                }
                .fixedSize()
            }
            .padding(16)
            .background(colors.panel, in: RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(colors.line, lineWidth: 1))

            Text("Workout sequence")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(colors.ink)
                .accessibilityAddTraits(.isHeader)

            VStack(spacing: 8) {
                ForEach(Array(blocks.enumerated()), id: \.element.id) { index, item in
                    HStack(spacing: 8) {
                        HStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 1)
                                .fill(item.block.accent(in: colors))
                                .frame(width: 3, height: 28)
                                .accessibilityHidden(true)
                            Text(String(format: "%02d", index + 1))
                                .font(.system(size: 15, weight: .medium))
                                .monospacedDigit()
                                .foregroundStyle(colors.ink)
                        }
                        .frame(width: 48, height: 52)
                        .background(colors.canvas, in: RoundedRectangle(cornerRadius: 5))
                        .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(colors.line, lineWidth: 1))

                        HStack(spacing: 12) {
                            if item.block.exercises.isEmpty {
                                Text(item.block.title)
                                    .fixedSize(horizontal: false, vertical: true)
                            } else {
                                WorkoutExerciseNames(exercises: item.block.exercises, colors: colors)
                            }
                            Spacer(minLength: 6)
                        }
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(colors.ink)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 8)
                        .frame(minHeight: 52)
                        .background(colors.panel, in: RoundedRectangle(cornerRadius: 6))
                        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(colors.line, lineWidth: 1))

                        ZStack(alignment: .bottomTrailing) {
                            Text(String(item.seconds))
                                .font(.system(size: 15, weight: .medium))
                                .monospacedDigit()
                                .foregroundStyle(colors.ink)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            Text("sec")
                                .font(.system(size: 9, weight: .medium))
                                .foregroundStyle(colors.secondary)
                                .padding(.bottom, 4)
                                .padding(.trailing, 5)
                        }
                        .frame(width: 66, height: 52)
                        .background(colors.canvas, in: RoundedRectangle(cornerRadius: 5))
                        .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(colors.line, lineWidth: 1))
                    }
                }
            }
        }
    }
}

private struct WorkoutNextButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    let colors: CatalogColors

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(enabled ? Palette.color(0x191919) : colors.secondary)
            .padding(.horizontal, 14)
            .frame(height: 32)
            .background(enabled ? colors.accent : colors.panel, in: RoundedRectangle(cornerRadius: 5))
            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(enabled ? Color.clear : colors.line, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

private extension WorkoutBlock {
    func accent(in colors: CatalogColors) -> Color {
        switch self {
        case .exercise, .combination: colors.accent
        case .rest: Palette.color(colors.dark ? 0x80A8CE : 0x426D97)
        }
    }
}

private struct SequenceBuilderView: View {
    let blocks: [TimedWorkoutBlock]
    let insert: (WorkoutBlock, Int) -> Void
    let move: (Int, Int) -> Void
    let remove: (UUID) -> Void
    let updateDuration: (UUID, Int) -> Void
    let insertExercise: (UUID, Exercise, Int) -> Void
    let removeExercise: (UUID, Int) -> Void
    let colors: CatalogColors
    private enum PickerTarget: Identifiable {
        case block(Int)
        case combination(UUID, Int)

        var id: String {
            switch self {
            case .block(let index): "block-\(index)"
            case .combination(let id, let position): "combination-\(id)-\(position)"
            }
        }

        var exercisesOnly: Bool {
            if case .combination = self { return true }
            return false
        }
    }

    @WorkoutState private var pickerTarget: PickerTarget?
    @WorkoutState private var lastInsertedItem: UUID?
    @WorkoutState private var lastInsertedPosition = 0

    var body: some View {
        VStack(spacing: 0) {
            if blocks.isEmpty {
                VStack(spacing: 15) {
                    insertionButton(at: 0)
                    Text("No blocks yet")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(colors.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 180)
            } else {
                ForEach(0...blocks.count, id: \.self) { index in
                    VStack(spacing: 0) {
                        if index > 0 { connector }
                        insertionButton(at: index)
                        if index < blocks.count {
                            connector
                            blockCard(blocks[index], index: index)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .sheet(item: $pickerTarget) { target in
            WorkoutBlockPicker(colors: colors, exercisesOnly: target.exercisesOnly, onPick: { block in
                switch target {
                case .block(let index):
                    insert(block, index)
                case .combination(let id, let position):
                    if case .exercise(let exercise) = block {
                        lastInsertedItem = id
                        lastInsertedPosition = position
                        insertExercise(id, exercise, position)
                    }
                }
                pickerTarget = nil
            }, onCancel: { pickerTarget = nil })
        }
    }

    private var connector: some View {
        Rectangle()
            .fill(colors.line)
            .frame(width: 1, height: 12)
            .accessibilityHidden(true)
    }

    private func insertionButton(at index: Int) -> some View {
        Button {
            pickerTarget = .block(index)
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(colors.ink)
                .frame(width: 32, height: 32)
                .background(colors.panel, in: Circle())
                .overlay(Circle().strokeBorder(colors.line, lineWidth: 1))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add block")
        .help("Add block")
    }

    private func blockCard(_ item: TimedWorkoutBlock, index: Int) -> some View {
        let block = item.block
        return HStack(spacing: 8) {
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 1)
                    .fill(block.accent(in: colors))
                    .frame(width: 3, height: 28)
                    .accessibilityHidden(true)
                Text(String(format: "%02d", index + 1))
                    .font(.system(size: 15, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(colors.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
            }
            .padding(.horizontal, 8)
            .frame(width: 48, height: 52)
            .background(colors.canvas, in: RoundedRectangle(cornerRadius: 5))
            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(colors.line, lineWidth: 1))

            exerciseCard(item)

            ZStack(alignment: .bottomTrailing) {
                SecondsField(seconds: item.seconds, color: colors.ink) { seconds in
                    updateDuration(item.id, seconds)
                }
                .id(item.id)
                .frame(width: 60, height: 24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                Text("sec")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(colors.secondary)
                    .padding(.bottom, 4)
                    .padding(.trailing, 5)
                    .accessibilityHidden(true)
            }
            .frame(width: 66, height: 52)
            .background(colors.canvas, in: RoundedRectangle(cornerRadius: 5))
            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(colors.line, lineWidth: 1))
            VStack(spacing: 0) {
                moveButton("Move up", icon: "chevron.up", index: index, destination: index - 1)
                Rectangle().fill(colors.line).frame(width: 16, height: 1).accessibilityHidden(true)
                moveButton("Move down", icon: "chevron.down", index: index, destination: index + 1)
            }
            .frame(width: 28, height: 52)
            .background(colors.canvas, in: RoundedRectangle(cornerRadius: 5))
            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(colors.line, lineWidth: 1))

            Button(role: .destructive) {
                remove(item.id)
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Palette.color(colors.dark ? 0xEE7777 : 0xB83A3A))
                    .frame(width: 40, height: 52)
                    .background(colors.canvas, in: RoundedRectangle(cornerRadius: 5))
                    .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(colors.line, lineWidth: 1))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove block")
            .help("Remove block")
        }
    }

    @ViewBuilder
    private func exerciseCard(_ item: TimedWorkoutBlock) -> some View {
        let exercises = item.block.exercises
        if exercises.isEmpty {
            Text(item.block.title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(colors.ink)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, minHeight: 52, maxHeight: 52, alignment: .leading)
                .background(colors.panel, in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(colors.line, lineWidth: 1))
        } else {
            HStack(spacing: 5) {
                combinationButton(item.id, at: 0)
                if exercises.count == 1 {
                    HStack(spacing: 8) {
                        Text(LocalizedStringKey(exercises[0].title))
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(colors.ink)
                            .lineLimit(2)
                            .minimumScaleFactor(0.8)
                        Spacer(minLength: 0)
                        ExerciseIndicators(exercise: exercises[0], colors: colors)
                    }
                        .padding(.horizontal, 12)
                        .frame(maxWidth: .infinity, minHeight: 52, maxHeight: 52, alignment: .leading)
                        .background(colors.panel, in: RoundedRectangle(cornerRadius: 6))
                        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(colors.line, lineWidth: 1))
                } else {
                    GeometryReader { geometry in
                        let separatorWidth: CGFloat = 34
                        let minimumCardWidth: CGFloat = exercises.contains { !$0.tags.isEmpty } ? 124 : 104
                        let cardWidth = max(minimumCardWidth, (geometry.size.width - CGFloat(exercises.count - 1) * separatorWidth) / CGFloat(exercises.count))
                        ScrollViewReader { proxy in
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 0) {
                                    ForEach(Array(exercises.enumerated()), id: \.offset) { index, exercise in
                                        if index > 0 {
                                            combinationButton(item.id, at: index)
                                                .frame(width: separatorWidth)
                                        }
                                        combinationCard(exercise, itemID: item.id, index: index, width: cardWidth)
                                            .id(index)
                                    }
                                }
                            }
                            .modifier(CombinationScrollIndicator(colors: colors))
                            .onChange(of: exercises.count) { count in
                                guard lastInsertedItem == item.id, count > 1 else { return }
                                proxy.scrollTo(min(lastInsertedPosition, count - 1), anchor: .center)
                                lastInsertedItem = nil
                            }
                        }
                    }
                    .frame(height: 52)
                }
                combinationButton(item.id, at: exercises.count)
            }
        }
    }

    private func combinationCard(_ exercise: Exercise, itemID: UUID, index: Int, width: CGFloat) -> some View {
        Text(LocalizedStringKey(exercise.title))
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(colors.ink)
            .lineLimit(3)
            .minimumScaleFactor(0.76)
            .padding(.leading, 8)
            .padding(.trailing, exercise.tags.isEmpty ? 18 : 32)
            .frame(width: width, height: 52, alignment: .leading)
            .background(colors.panel, in: RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(colors.line, lineWidth: 1))
            .overlay(alignment: .topTrailing) {
                Button { removeExercise(itemID, index) } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(colors.secondary)
                        .frame(width: 21, height: 21)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove exercise")
                .help(Text(LocalizedStringKey(exercise.title)))
            }
            .overlay(alignment: .bottomTrailing) {
                ExerciseIndicators(exercise: exercise, colors: colors, compact: true)
                    .padding(.trailing, 3)
                    .padding(.bottom, 4)
            }
    }

    private func combinationButton(_ itemID: UUID, at position: Int) -> some View {
        Button {
            pickerTarget = .combination(itemID, position)
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(colors.ink)
                .frame(width: 24, height: 24)
                .background(colors.panel, in: Circle())
                .overlay(Circle().strokeBorder(colors.line, lineWidth: 1))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add exercise to combination")
        .help("Add exercise to combination")
    }

    private func moveButton(_ title: LocalizedStringKey, icon: String, index: Int, destination: Int) -> some View {
        Button { move(index, destination) } label: {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .frame(width: 28, height: 25.5)
                .contentShape(Rectangle())
        }
        .buttonStyle(WorkoutMoveButtonStyle(colors: colors))
        .disabled(!blocks.indices.contains(destination))
        .accessibilityLabel(Text(title))
        .help(Text(title))
    }
}

// The indicator occupies no layout space and never receives input. Its thumb
// represents the visible fraction of the combination, including both endpoints.
private struct CombinationScrollIndicator: ViewModifier {
    private struct Metrics: Equatable {
        var viewport: CGFloat = 0
        var content: CGFloat = 0
        var offset: CGFloat = 0

        var overflowing: Bool { viewport > 0 && content - viewport > 1 }
        var fraction: CGFloat { overflowing ? viewport / content : 1 }
        var progress: CGFloat {
            overflowing ? min(1, max(0, offset / (content - viewport))) : 0
        }
    }

    let colors: CatalogColors
    @State private var metrics = Metrics()

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: Metrics.self) { geometry in
                Metrics(viewport: geometry.containerSize.width,
                        content: geometry.contentSize.width,
                        offset: geometry.visibleRect.minX)
            } action: { _, newMetrics in
                metrics = newMetrics
            }
            .overlay(alignment: .bottom) {
                if metrics.overflowing {
                    GeometryReader { geometry in
                        let width = geometry.size.width
                        let thumbWidth = min(width, max(18, width * metrics.fraction))
                        ZStack(alignment: .leading) {
                            Capsule().fill(colors.line)
                            Capsule()
                                .fill(colors.secondary.opacity(0.7))
                                .frame(width: thumbWidth)
                                .offset(x: (width - thumbWidth) * metrics.progress)
                        }
                    }
                    .frame(height: 3)
                    .offset(y: 5)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                }
            }
    }
}

private struct SecondsField: NSViewRepresentable {
    let seconds: Int
    let color: Color
    let onChange: (Int) -> Void

    func makeNSView(context: Context) -> SecondsTextField {
        let field = SecondsTextField()
        field.isBordered = false
        field.drawsBackground = false
        field.alignment = .center
        field.font = NSFont.monospacedDigitSystemFont(ofSize: 15, weight: .medium)
        field.focusRingType = .none
        field.setAccessibilityLabel(NSLocalizedString("Duration in seconds", comment: ""))
        field.delegate = field
        return field
    }

    func updateNSView(_ field: SecondsTextField, context: Context) {
        field.textColor = NSColor(color)
        field.onChange = onChange
        if field.seconds != seconds || field.stringValue.isEmpty && field.currentEditor() == nil {
            field.seconds = seconds
            field.stringValue = String(seconds)
        }
    }
}

private final class SecondsTextField: NSTextField, NSTextFieldDelegate {
    var seconds = 0
    var onChange: (Int) -> Void = { _ in }
    private var wheelRemainder: CGFloat = 0
    private var wheelMonitor: Any?
    private var ownsScrollGesture = false
    private var hoverTracking: NSTrackingArea?
    private var isHovered = false

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let hoverTracking { removeTrackingArea(hoverTracking) }
        let tracking = NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeInKeyWindow, .inVisibleRect], owner: self, userInfo: nil)
        addTrackingArea(tracking)
        hoverTracking = tracking
    }

    override func mouseEntered(with event: NSEvent) {
        isHovered = true
    }

    override func mouseExited(with event: NSEvent) {
        isHovered = false
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if let wheelMonitor {
            NSEvent.removeMonitor(wheelMonitor)
            self.wheelMonitor = nil
        }
        ownsScrollGesture = false
        isHovered = false
        guard window != nil else { return }
        wheelMonitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
            guard let self, let window = self.window, event.window === window else { return event }
            // Keep the entire native scroll gesture, including its momentum,
            // bound to the field where the gesture began.
            if event.momentumPhase != [] {
                guard self.ownsScrollGesture else { return event }
                self.adjustSeconds(with: event)
                if event.momentumPhase == .ended || event.momentumPhase == .cancelled {
                    self.ownsScrollGesture = false
                    self.wheelRemainder = 0
                }
                return nil
            }
            if event.phase == .began || event.phase == .mayBegin {
                self.ownsScrollGesture = self.isHovered
                self.wheelRemainder = 0
            }
            if event.phase == [] {
                self.ownsScrollGesture = false
                guard self.isHovered else { return event }
            } else {
                guard self.ownsScrollGesture else { return event }
            }
            self.adjustSeconds(with: event)
            if event.phase == .cancelled {
                self.ownsScrollGesture = false
                self.wheelRemainder = 0
            }
            return nil
        }
    }

    deinit {
        if let wheelMonitor { NSEvent.removeMonitor(wheelMonitor) }
    }

    func controlTextDidChange(_ notification: Notification) {
        let digits = String(stringValue.filter { $0.isASCII && $0.isNumber }.prefix(4))
        if digits != stringValue {
            stringValue = digits
        }
        if let value = Int(digits), value > 0, value != seconds {
            seconds = value
            onChange(value)
        }
    }

    func controlTextDidEndEditing(_ notification: Notification) {
        stringValue = String(seconds)
    }

    private func adjustSeconds(with event: NSEvent) {
        guard abs(event.scrollingDeltaY) > abs(event.scrollingDeltaX) else { return }
        let threshold: CGFloat = event.hasPreciseScrollingDeltas ? 24 : 2
        if event.phase == .began { wheelRemainder = 0 }
        wheelRemainder += event.scrollingDeltaY
        let rawStep = Int(wheelRemainder / threshold)
        let limit = event.hasPreciseScrollingDeltas ? 4 : 1
        let step = min(max(rawStep, -limit), limit)
        if step != 0 { wheelRemainder.formTruncatingRemainder(dividingBy: threshold) }
        guard step != 0 else { return }
        let value = min(max(seconds + step, 1), 9999)
        guard value != seconds else { return }
        seconds = value
        stringValue = String(value)
        onChange(value)
    }
}

private struct WorkoutMoveButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    let colors: CatalogColors

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(enabled ? colors.ink : colors.secondary.opacity(0.35))
            .background(configuration.isPressed ? colors.line : Color.clear, in: RoundedRectangle(cornerRadius: 4))
    }
}

private struct WorkoutBlockPicker: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @WorkoutState private var hoveredExercise: Exercise? = nil
    @WorkoutState private var hoverLocation: CGPoint? = nil
    let colors: CatalogColors
    var exercisesOnly = false
    let onPick: (WorkoutBlock) -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button("Cancel", action: onCancel)
                    .keyboardShortcut(.cancelAction)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            GeometryReader { viewport in
              ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !exercisesOnly {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Rest")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(colors.secondary)
                            .accessibilityAddTraits(.isHeader)
                        pickerRow(.rest)
                    }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Exercises")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(colors.secondary)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(Exercise.allCases, id: \.self) { exercise in
                            pickerRow(.exercise(exercise))
                        }
                    }
                }
                .padding(20)
              }
              .onPreferenceChange(CatalogHoverBounds.self) { bounds in
                  guard let bounds, let hoverLocation else { return }
                  let visibleBounds = bounds.intersection(viewport.frame(in: .global))
                  if visibleBounds.isNull || !visibleBounds.contains(hoverLocation) {
                      clearHover()
                  }
              }
            }
        }
        .frame(width: 420, height: 410)
        .background(colors.canvas)
        .onDisappear(perform: clearHover)
    }

    private func clearHover() {
        hoveredExercise = nil
        hoverLocation = nil
    }

    private func pickerRow(_ block: WorkoutBlock) -> some View {
        let exercise = block.exercises.first
        let hovered = exercise != nil && hoveredExercise == exercise
        return Button(action: { clearHover(); onPick(block) }) {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 1)
                    .fill(block.accent(in: colors))
                    .frame(width: 3, height: 26)
                    .accessibilityHidden(true)
                if let exercise {
                    CatalogArtwork(exercise: exercise, animated: hovered && !reduceMotion, inset: 4)
                        .frame(width: 48, height: 48)
                        .background(Palette.color(0x222222), in: RoundedRectangle(cornerRadius: 4))
                        .accessibilityHidden(true)
                }
                Text(block.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(colors.ink)
                Spacer(minLength: 6)
                if let exercise = block.exercises.first {
                    ExerciseIndicators(exercise: exercise, colors: colors)
                }
                Image(systemName: "plus")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(colors.secondary)
                    .accessibilityHidden(true)
            }
            .padding(9)
            .background(colors.panel, in: RoundedRectangle(cornerRadius: 6))
            .overlay {
                RoundedRectangle(cornerRadius: 6)
                    .strokeBorder(hovered ? colors.line : Color.clear, lineWidth: 1)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background {
            if hovered {
                GeometryReader { geometry in
                    Color.clear.preference(key: CatalogHoverBounds.self,
                                           value: geometry.frame(in: .global))
                }
            }
        }
        .onContinuousHover(coordinateSpace: .global) { phase in
            guard let exercise else { return }
            switch phase {
            case .active(let location):
                hoveredExercise = exercise
                hoverLocation = location
            case .ended:
                if hoveredExercise == exercise { clearHover() }
            }
        }
    }
}
