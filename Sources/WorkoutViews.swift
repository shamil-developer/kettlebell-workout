import SwiftUI

struct WorkoutsView: View {
    @Environment(\.colorScheme) private var scheme
    let openWorkout: () -> Void
    private var c: CatalogColors { CatalogColors(dark: scheme == .dark) }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                Text("Workouts")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(c.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 12)
                Button(action: openWorkout) {
                    Label("New workout", systemImage: "plus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Palette.color(0x191919))
                        .padding(.horizontal, 13)
                        .padding(.vertical, 8)
                        .background(c.accent, in: RoundedRectangle(cornerRadius: 5))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 18)
            Rectangle().fill(c.line).frame(height: 1).accessibilityHidden(true)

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
            CatalogFooter(colors: c)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(c.canvas)
    }
}

private typealias WorkoutState<Value> = SwiftUI.State<Value>

private enum WorkoutBlock {
    case exercise(Exercise)
    case rest

    var title: LocalizedStringKey {
        switch self {
        case .exercise(let exercise): LocalizedStringKey(exercise.title)
        case .rest: "Rest"
        }
    }

    var icon: String {
        switch self {
        case .exercise: "figure.strengthtraining.functional"
        case .rest: "pause"
        }
    }
}

struct NewWorkoutView: View {
    @WorkoutState private var step = 1
    @WorkoutState private var name = ""
    @WorkoutState private var description = ""
    @WorkoutState private var blocks: [WorkoutBlock] = []
    @Environment(\.colorScheme) private var scheme
    let goBack: () -> Void
    private var c: CatalogColors { CatalogColors(dark: scheme == .dark) }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button(action: { if step == 1 { goBack() } else { step = 1 } }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(c.secondary)
                        .frame(width: 26, height: 30)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Workouts")
                .help("Workouts")
                .keyboardShortcut(.cancelAction)
                Text("New workout")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(c.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text(LocalizedStringKey(step == 1 ? "Step 1 of 3" : "Step 2 of 3"))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(c.secondary)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 18)
            Rectangle().fill(c.line).frame(height: 1).accessibilityHidden(true)
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    HStack(spacing: 5) {
                        ForEach(0..<3, id: \.self) { index in
                            Capsule()
                                .fill(index < step ? c.accent : c.line)
                                .frame(height: 4)
                        }
                    }
                    .accessibilityHidden(true)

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
                    HStack {
                        Spacer()
                        Button(action: { step = 2 }) {
                            HStack(spacing: 10) {
                                Text("Next")
                                    .font(.system(size: 13, weight: .semibold))
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11, weight: .semibold))
                                    .accessibilityHidden(true)
                            }
                        }
                        .buttonStyle(WorkoutNextButtonStyle(colors: c))
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    } else {
                        SequenceBuilderView(blocks: blocks, insert: { block, index in
                            blocks.insert(block, at: index)
                        }, move: moveBlock, colors: c)
                    }
                }
                .frame(maxWidth: 460, alignment: .leading)
                .padding(.horizontal, 28)
                .padding(.top, 36)
                .padding(.bottom, 28)
                .frame(maxWidth: .infinity, alignment: .center)
            }
            CatalogFooter(colors: c)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(c.canvas)
    }

    private func moveBlock(_ index: Int, to destination: Int) {
        guard blocks.indices.contains(index), blocks.indices.contains(destination) else { return }
        blocks.swapAt(index, destination)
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
        case .exercise: colors.accent
        case .rest: Palette.color(colors.dark ? 0x80A8CE : 0x426D97)
        }
    }
}

private struct SequenceBuilderView: View {
    let blocks: [WorkoutBlock]
    let insert: (WorkoutBlock, Int) -> Void
    let move: (Int, Int) -> Void
    let colors: CatalogColors
    @WorkoutState private var insertionIndex = 0
    @WorkoutState private var showPicker = false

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
        .sheet(isPresented: $showPicker) {
            WorkoutBlockPicker(colors: colors, onPick: { block in
                insert(block, insertionIndex)
                showPicker = false
            }, onCancel: { showPicker = false })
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
            insertionIndex = index
            showPicker = true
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

    private func blockCard(_ block: WorkoutBlock, index: Int) -> some View {
        HStack(spacing: 8) {
            Color.clear.frame(width: 28).accessibilityHidden(true)
            HStack(spacing: 12) {
                Rectangle()
                    .fill(block.accent(in: colors))
                    .frame(width: 3, height: 28)
                    .accessibilityHidden(true)
                Image(systemName: block.icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(block.accent(in: colors))
                    .frame(width: 24)
                    .accessibilityHidden(true)
                Text(block.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(colors.ink)
                Spacer(minLength: 6)
                Text(String(format: "%02d", index + 1))
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(colors.secondary)
            }
            .padding(.horizontal, 13)
            .frame(height: 52)
            .background(colors.panel, in: RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(colors.line, lineWidth: 1))

            VStack(spacing: 0) {
                moveButton("Move up", icon: "chevron.up", index: index, destination: index - 1)
                Rectangle().fill(colors.line).frame(width: 16, height: 1).accessibilityHidden(true)
                moveButton("Move down", icon: "chevron.down", index: index, destination: index + 1)
            }
            .frame(width: 28, height: 52)
            .background(colors.canvas, in: RoundedRectangle(cornerRadius: 5))
            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(colors.line, lineWidth: 1))
        }
        .padding(.horizontal, -24)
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
    let colors: CatalogColors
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
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Rest")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(colors.secondary)
                            .accessibilityAddTraits(.isHeader)
                        pickerRow(.rest)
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
        }
        .frame(width: 420, height: 410)
        .background(colors.canvas)
    }

    private func pickerRow(_ block: WorkoutBlock) -> some View {
        Button(action: { onPick(block) }) {
            HStack(spacing: 12) {
                Image(systemName: block.icon)
                    .font(.system(size: 16))
                    .foregroundStyle(block.accent(in: colors))
                    .frame(width: 34, height: 34)
                    .background(block.accent(in: colors).opacity(0.12), in: RoundedRectangle(cornerRadius: 5))
                    .accessibilityHidden(true)
                Text(block.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(colors.ink)
                Spacer()
                Image(systemName: "plus")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(colors.secondary)
                    .accessibilityHidden(true)
            }
            .padding(9)
            .background(colors.panel, in: RoundedRectangle(cornerRadius: 6))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
