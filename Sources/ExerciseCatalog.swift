import SwiftUI

struct CatalogColors {
    let dark: Bool
    var canvas: Color { Palette.color(dark ? 0x191919 : 0xF4F3EF) }
    var ink: Color { Palette.color(dark ? 0xF4F3EF : 0x191919) }
    var secondary: Color { Palette.color(dark ? 0xBDBCB6 : 0x454545) }
    var line: Color { Palette.color(dark ? 0x424242 : 0xCDCCC6) }
    var panel: Color { Palette.color(dark ? 0x222222 : 0xE9E8E3) }
    var accent: Color { Palette.color(0xE95C25) }
}

private typealias CatalogState<Value> = SwiftUI.State<Value>

struct CatalogHoverBounds: PreferenceKey {
    static let defaultValue: CGRect? = nil

    static func reduce(value: inout CGRect?, nextValue: () -> CGRect?) {
        value = nextValue() ?? value
    }
}

struct ExerciseCatalogView: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @CatalogState private var hoveredExercise: Exercise? = nil
    @CatalogState private var hoverLocation: CGPoint? = nil
    let isActive: Bool
    let goBack: () -> Void
    let openExercise: (Exercise) -> Void
    private var c: CatalogColors { CatalogColors(dark: scheme == .dark) }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: goBack) {
                    Label("Back", systemImage: "chevron.left")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(c.ink)
                        .padding(.horizontal, 14)
                        .frame(height: 38)
                        .background(c.panel, in: RoundedRectangle(cornerRadius: 6))
                        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(c.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .keyboardShortcut(.cancelAction)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 18)
            Rectangle().fill(c.line).frame(height: 1).accessibilityHidden(true)
            GeometryReader { viewport in
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("EXERCISES")
                                .font(.system(size: 34, weight: .heavy))
                                .foregroundStyle(c.ink)
                                .accessibilityAddTraits(.isHeader)
                            Text("Explore movements and learn the technique.")
                                .font(.system(size: 15))
                                .foregroundStyle(c.secondary)
                        }

                        Rectangle().fill(c.line).frame(height: 1).accessibilityHidden(true)
                        ForEach(ExerciseGroup.allCases, id: \.self) { group in
                            Text(LocalizedStringKey(group.title))
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(c.secondary)
                                .accessibilityAddTraits(.isHeader)
                                .padding(.top, 4)
                            ForEach(group.exercises, id: \.self) { exercise in
                                exerciseCard(exercise)
                                Rectangle().fill(c.line).frame(height: 1).accessibilityHidden(true)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(32)
                }
                .onPreferenceChange(CatalogHoverBounds.self) { bounds in
                    // Scrolling can move a row away from a stationary pointer.
                    // Stop its player even when AppKit has not sent a hover exit.
                    guard let bounds, let hoverLocation else { return }
                    let visibleBounds = bounds.intersection(viewport.frame(in: .global))
                    if visibleBounds.isNull || !visibleBounds.contains(hoverLocation) {
                        clearHover()
                    }
                }
            }
        }
        .onChange(of: isActive) { active in
            if !active { clearHover() }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(c.canvas)
    }

    private func clearHover() {
        hoveredExercise = nil
        hoverLocation = nil
    }

    private func exerciseCard(_ exercise: Exercise) -> some View {
        let hovered = isActive && hoveredExercise == exercise
        return Button(action: {
            clearHover()
            openExercise(exercise)
        }) {
            HStack(spacing: 20) {
                CatalogArtwork(exercise: exercise, animated: hovered && !reduceMotion)
                    .frame(width: 116, height: 116)
                    .background(Palette.color(0x222222))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 6) {
                    Text(LocalizedStringKey(exercise.title))
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(c.ink)
                    Text(LocalizedStringKey(exercise.subtitle))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(c.secondary)
                    Text(LocalizedStringKey(exercise.summary))
                        .font(.system(size: 14))
                        .foregroundStyle(c.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                ExerciseDifficultyBadge(difficulty: exercise.difficulty, colors: c)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(c.secondary)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background {
            RoundedRectangle(cornerRadius: 5)
                .fill(hovered ? c.panel : Color.clear)
                .overlay {
                    RoundedRectangle(cornerRadius: 5)
                        .strokeBorder(hovered ? c.line : Color.clear, lineWidth: 1)
                }
                .padding(-6)
                .accessibilityHidden(true)
        }
        .background {
            if hovered {
                GeometryReader { geometry in
                    Color.clear.preference(key: CatalogHoverBounds.self,
                                           value: geometry.frame(in: .global))
                }
            }
        }
        .onContinuousHover(coordinateSpace: .global) { phase in
            switch phase {
            case .active(let location):
                guard isActive else { return }
                hoveredExercise = exercise
                hoverLocation = location
            case .ended:
                if hoveredExercise == exercise { clearHover() }
            }
        }
    }
}

/// The hover player sleeps until each asset's actual frame boundary rather than
/// ticking all catalog cards. Removing this branch cancels its task immediately;
/// the ordinary preview has no animation clock.
struct CatalogArtwork: View {
    let exercise: Exercise
    let animated: Bool
    var inset: CGFloat = 8

    var body: some View {
        if animated {
            CatalogHoverPlayer(exercise: exercise, inset: inset)
        } else {
            artwork(exercise.preview)
        }
    }

    @ViewBuilder
    private func artwork(_ name: String) -> some View {
        if let image = FramePlayer.artwork(folder: exercise.sequence.folder, name: name) {
            Image(nsImage: image)
                .resizable()
                .scaledToFit()
                .padding(inset)
        }
    }
}

private struct CatalogHoverPlayer: View {
    let exercise: Exercise
    let inset: CGFloat
    @CatalogState private var frameName: String? = nil

    var body: some View {
        Group {
            if let image = FramePlayer.artwork(folder: exercise.sequence.folder,
                                               name: frameName ?? exercise.preview) {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFit()
                    .padding(inset)
            }
        }
        .task {
            let frames = exercise.sequence.frames
            var index = 0
            while !Task.isCancelled {
                let frame = frames[index]
                frameName = frame.name
                do {
                    try await Task.sleep(nanoseconds: UInt64(frame.durationMilliseconds) * 1_000_000)
                } catch {
                    break
                }
                index = (index + 1) % frames.count
            }
        }
    }
}

struct ExerciseDetailView: View {
    let exercise: Exercise
    @Environment(\.colorScheme) private var scheme
    let goBack: () -> Void
    private var c: CatalogColors { CatalogColors(dark: scheme == .dark) }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Button(action: goBack) {
                        Label("Exercises", systemImage: "chevron.left")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(c.ink)
                    }
                    .buttonStyle(.plain)
                    .keyboardShortcut(.cancelAction)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .center, spacing: 12) {
                            Text(LocalizedStringKey(exercise == .swing ? "KETTLEBELL SWING" : exercise.title))
                                .textCase(.uppercase)
                                .font(.system(size: 32, weight: .heavy))
                                .foregroundStyle(c.ink)
                                .accessibilityAddTraits(.isHeader)
                            ExerciseDifficultyBadge(difficulty: exercise.difficulty, colors: c)
                        }
                        Text(LocalizedStringKey(exercise == .swing ? "Two-handed · Hip hinge · Conditioning" : exercise.subtitle))
                            .font(.system(size: 15))
                            .foregroundStyle(c.secondary)
                    }
                    FramePlayer(sequence: exercise.sequence)
                        .frame(height: 260)
                        .frame(maxWidth: .infinity)
                        .background(Palette.color(0x222222))
                    Group {
                        if let artworkURL = exercise.artworkURL {
                            Link(LocalizedStringKey(exercise.artworkCredit), destination: artworkURL)
                        } else {
                            Text(LocalizedStringKey(exercise.artworkCredit))
                        }
                    }
                    .font(.system(size: 11))
                    .foregroundStyle(c.secondary)

                    Text("Technique")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(c.ink)
                        .accessibilityAddTraits(.isHeader)
                    if exercise == .swing {
                    instruction("01", "Set up", "Stand with feet about shoulder-width apart. Grip the bell with both hands and send the hips back with a neutral spine.")
                    instruction("02", "Drive", "Extend the hips and knees. Let the bell rise to chest or shoulder height from the hip drive, not an arm lift.")
                    instruction("03", "Return", "Allow the bell to fall, then hinge at the hips as it passes between the legs. Keep the movement controlled.")
                    Text("Learn the hip hinge with a manageable weight before practicing the swing. The frame loop is a simplified movement demonstration, not a prescribed training cadence.")
                        .font(.system(size: 13))
                        .foregroundStyle(c.secondary)
                    } else {
                        Text(LocalizedStringKey(exercise.technique))
                            .font(.system(size: 14))
                            .foregroundStyle(c.secondary)
                        Text("Use a manageable weight. The frame loop illustrates positions, not a prescribed training cadence.")
                            .font(.system(size: 13))
                            .foregroundStyle(c.secondary)
                    }
                    Link(LocalizedStringKey(exercise.techniqueReferenceTitle), destination: exercise.techniqueURL)
                        .font(.system(size: 12))
                        .foregroundStyle(c.ink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(32)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(c.canvas)
    }

    private func instruction(_ number: String, _ title: LocalizedStringKey, _ text: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(number)
                .font(.system(size: 15, weight: .bold, design: .monospaced))
                .foregroundStyle(c.secondary)
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.system(size: 15, weight: .semibold)).foregroundStyle(c.ink)
                Text(text).font(.system(size: 14)).foregroundStyle(c.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
