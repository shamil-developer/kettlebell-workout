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

struct NewWorkoutView: View {
    @WorkoutState private var step = 1
    @WorkoutState private var name = ""
    @WorkoutState private var description = ""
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
