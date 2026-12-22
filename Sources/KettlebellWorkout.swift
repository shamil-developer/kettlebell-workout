import SwiftUI
import AppKit

@main
struct KettlebellWorkoutApp: App {
    var body: some Scene {
        WindowGroup("Kettlebell Workout") {
            HomeWindow()
        }
        .defaultSize(width: 920, height: 560)
        .windowResizability(.contentMinSize)
    }
}

enum Palette {
    static func color(_ hex: UInt32) -> Color {
        Color(red: Double((hex >> 16) & 255) / 255,
              green: Double((hex >> 8) & 255) / 255,
              blue: Double(hex & 255) / 255)
    }
}

private typealias RouteState<Value> = SwiftUI.State<Value>

private enum Page: Equatable { case home, exercises, detail(Exercise), workouts, newWorkout, editWorkout(SavedWorkout), startWorkout(SavedWorkout) }

private struct HomeWindow: View {
    @Environment(\.colorScheme) private var scheme

    @RouteState private var page: Page = .home
    @RouteState private var hasOpenedCatalog = false
    @RouteState private var pendingPlaybackDestination: Page? = nil
    @RouteState private var playbackNavigationRequest = 0

    private var inCatalog: Bool {
        switch page { case .exercises, .detail: true; default: false }
    }

    private var inWorkouts: Bool {
        switch page { case .workouts, .newWorkout, .editWorkout, .startWorkout: true; default: false }
    }

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                sidebarItem("Home", icon: "house", selected: page == .home) {
                    navigate(to: .home)
                }
                sidebarItem("Exercises", icon: "figure.strengthtraining.functional", selected: inCatalog) {
                    navigate(to: .exercises)
                }
                sidebarItem("Workouts", icon: "list.bullet.clipboard", selected: inWorkouts) {
                    navigate(to: .workouts)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.top, 16)
            .frame(width: 212)
            .frame(maxHeight: .infinity, alignment: .topLeading)
            .background(Palette.color(scheme == .dark ? 0x222222 : 0xE9E8E3))
            Rectangle()
                .fill(Palette.color(scheme == .dark ? 0x424242 : 0xCDCCC6))
                .frame(width: 1)
                .accessibilityHidden(true)
            ZStack {
                // Once opened, keep the native scroll view mounted for the
                // lifetime of this window. Its exact offset survives any route.
                if hasOpenedCatalog {
                    ExerciseCatalogView(isActive: page == .exercises) { page = .detail($0) }
                        .opacity(page == .exercises ? 1 : 0)
                        .allowsHitTesting(page == .exercises)
                        .accessibilityHidden(page != .exercises)
                        .disabled(page != .exercises)
                }
                switch page {
                case .home:
                    HomeView()
                case .exercises:
                    EmptyView()
                case .detail(let exercise):
                    ExerciseDetailView(exercise: exercise) { page = .exercises }
                case .workouts:
                    WorkoutsView(openWorkout: { page = .newWorkout }, editWorkout: { page = .editWorkout($0) }, startWorkout: { page = .startWorkout($0) })
                case .newWorkout:
                    NewWorkoutView { page = .workouts }
                case .editWorkout(let workout):
                    NewWorkoutView(workout: workout) { page = .workouts }
                case .startWorkout(let workout):
                    WorkoutPlaybackView(workout: workout,
                                        navigationRequest: playbackNavigationRequest,
                                        cancelNavigation: { pendingPlaybackDestination = nil }) {
                        let destination = pendingPlaybackDestination ?? .workouts
                        pendingPlaybackDestination = nil
                        show(destination)
                    }
                }
            }
        }
        .frame(minWidth: 660, minHeight: 420)
    }

    private func navigate(to destination: Page) {
        if case .startWorkout = page {
            pendingPlaybackDestination = destination
            playbackNavigationRequest += 1
        } else {
            show(destination)
        }
    }

    private func show(_ destination: Page) {
        if destination == .exercises { hasOpenedCatalog = true }
        page = destination
    }

    private func sidebarItem(_ title: LocalizedStringKey, icon: String, selected: Bool,
                             action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Palette.color(scheme == .dark ? 0xF4F3EF : 0x191919))
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, minHeight: 34, alignment: .leading)
                .background(selected ? Palette.color(scheme == .dark ? 0x353535 : 0xDAD9D2) : Color.clear,
                            in: RoundedRectangle(cornerRadius: 5))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private struct HomeView: View {
    @Environment(\.colorScheme) private var scheme
    private var dark: Bool { scheme == .dark }
    private var canvas: Color { Palette.color(dark ? 0x191919 : 0xF4F3EF) }
    private var ink: Color { Palette.color(dark ? 0xF4F3EF : 0x191919) }
    private var secondary: Color { Palette.color(dark ? 0xBDBCB6 : 0x454545) }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: 16) {
                Rectangle()
                    .fill(Palette.color(0xE95C25))
                    .frame(width: 47, height: 6)
                    .accessibilityHidden(true)
                Text("KETTLEBELL\nWORKOUT.")
                    .font(.system(size: 50, weight: .heavy))
                    .lineSpacing(-3)
                    .lineLimit(2)
                    .minimumScaleFactor(0.65)
                    .foregroundStyle(ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text("Make every session count.")
                    .font(.system(size: 17))
                    .foregroundStyle(secondary)
            }
            .padding(.horizontal, 48)
            .padding(.vertical, 32)
            .frame(maxWidth: .infinity, alignment: .leading)
            Spacer(minLength: 0)

        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(canvas)
    }
}
