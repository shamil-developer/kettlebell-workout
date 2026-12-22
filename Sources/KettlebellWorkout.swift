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

private enum Page: Equatable { case exercises, detail(Exercise), workouts, newWorkout, editWorkout(SavedWorkout), startWorkout(SavedWorkout) }

private struct HomeWindow: View {
    @RouteState private var page: Page = .workouts
    @RouteState private var hasOpenedCatalog = false

    var body: some View {
        ZStack {
            // Keep the catalog's native scroll view mounted after its first opening.
            // Returning from detail or the workout list retains its exact offset.
            if hasOpenedCatalog {
                ExerciseCatalogView(isActive: page == .exercises,
                                    goBack: { page = .workouts },
                                    openExercise: { page = .detail($0) })
                    .opacity(page == .exercises ? 1 : 0)
                    .allowsHitTesting(page == .exercises)
                    .accessibilityHidden(page != .exercises)
                    .disabled(page != .exercises)
            }
            switch page {
            case .exercises:
                EmptyView()
            case .detail(let exercise):
                ExerciseDetailView(exercise: exercise) { page = .exercises }
            case .workouts:
                WorkoutsView(openWorkout: { page = .newWorkout },
                             openCatalog: { hasOpenedCatalog = true; page = .exercises },
                             editWorkout: { page = .editWorkout($0) },
                             startWorkout: { page = .startWorkout($0) })
            case .newWorkout:
                NewWorkoutView { page = .workouts }
            case .editWorkout(let workout):
                NewWorkoutView(workout: workout) { page = .workouts }
            case .startWorkout(let workout):
                WorkoutPlaybackView(workout: workout) { page = .workouts }
            }
        }
        .frame(minWidth: 660, minHeight: 420)
    }
}
