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

struct NewWorkoutView: View {
    @Environment(\.colorScheme) private var scheme
    let goBack: () -> Void
    private var c: CatalogColors { CatalogColors(dark: scheme == .dark) }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button(action: goBack) {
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
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 18)
            Rectangle().fill(c.line).frame(height: 1).accessibilityHidden(true)
            Spacer(minLength: 0)
            CatalogFooter(colors: c)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(c.canvas)
    }
}
