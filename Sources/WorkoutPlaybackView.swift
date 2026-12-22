import SwiftUI
import AppKit

private typealias PlaybackState<Value> = SwiftUI.State<Value>

struct WorkoutPlaybackView: View {
    let workout: SavedWorkout
    let exit: () -> Void
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @PlaybackState private var playback: WorkoutPlayback
    @AppStorage("workoutSoundEnabled") private var soundEnabled = true
    @PlaybackState private var confirmEnd = false
    @PlaybackState private var resumeAfterCancel = false
    private var c: CatalogColors { CatalogColors(dark: scheme == .dark) }
    private var restBlocks: [Bool] { workout.blocks.map { if case .rest = $0.block { return true }; return false } }

    init(workout: SavedWorkout, exit: @escaping () -> Void) {
        self.workout = workout
        self.exit = exit
        _playback = PlaybackState(initialValue: WorkoutPlayback(durations: workout.blocks.map(\.seconds)))
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(workout.name)
                    .font(.system(size: 22, weight: .semibold))
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if !playback.finished {
                    Text("\(playback.index + 1) / \(workout.blocks.count)")
                        .font(.system(size: 15, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(c.secondary)
                }
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 18)
            Rectangle().fill(c.line).frame(height: 1).accessibilityHidden(true)

            if playback.finished {
                VStack(spacing: 15) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 50, weight: .light))
                        .foregroundStyle(c.accent)
                    Text("Workout complete")
                        .font(.system(size: 25, weight: .semibold))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                GeometryReader { viewport in
                    ScrollViewReader { proxy in
                        ScrollView {
                            VStack(spacing: 12) {
                                ForEach(Array(workout.blocks.enumerated()).filter { $0.offset >= playback.index }, id: \.element.id) { index, item in
                                    if index == playback.index {
                                        activeCard(item, viewportHeight: viewport.size.height)
                                            .id(item.id)
                                    } else {
                                        queuedCard(item, isNext: index == playback.index + 1)
                                            .id(item.id)
                                    }
                                }
                            }
                            .frame(maxWidth: 620)
                            .padding(24)
                            .frame(maxWidth: .infinity)
                        }
                        .onChange(of: playback.index) { index in
                            guard workout.blocks.indices.contains(index) else { return }
                            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                                proxy.scrollTo(workout.blocks[index].id, anchor: .top)
                            }
                        }
                    }
                }
            }
            Rectangle().fill(c.line).frame(height: 1).accessibilityHidden(true)
            HStack {
                Button(action: requestExit) {
                    Label(playback.finished ? "Exit" : "End workout", systemImage: playback.finished ? "chevron.left" : "stop.fill")
                        .font(.system(size: 14, weight: .medium))
                        .padding(.horizontal, 14)
                        .frame(height: 38)
                        .background(c.panel, in: RoundedRectangle(cornerRadius: 6))
                        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(c.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
                Spacer()
                if !playback.finished {
                    Button {
                        soundEnabled.toggle()
                        if !soundEnabled { WorkoutSound.stop() }
                    } label: {
                        Image(systemName: soundEnabled ? "speaker.wave.2" : "speaker.slash")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(soundEnabled ? c.ink : c.secondary)
                            .frame(width: 42, height: 38)
                            .background(c.panel, in: RoundedRectangle(cornerRadius: 6))
                            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(c.line, lineWidth: 1))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(LocalizedStringKey(soundEnabled ? "Mute workout sounds" : "Unmute workout sounds")))
                    .help(Text(LocalizedStringKey(soundEnabled ? "Mute workout sounds" : "Unmute workout sounds")))
                    Button {
                        playback.togglePause(at: ProcessInfo.processInfo.systemUptime)
                        if playback.paused { WorkoutSound.stop() }
                    } label: {
                        Label(playback.paused ? "Resume" : "Pause workout", systemImage: playback.paused ? "play.fill" : "pause.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Palette.color(0x191919))
                            .padding(.horizontal, 18)
                            .frame(height: 38)
                            .background(c.accent, in: RoundedRectangle(cornerRadius: 6))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 12)
        }
        .foregroundStyle(c.ink)
        .background(c.canvas)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .alert("End workout?", isPresented: $confirmEnd) {
            Button("Cancel", role: .cancel) {
                if resumeAfterCancel && playback.paused {
                    playback.togglePause(at: ProcessInfo.processInfo.systemUptime)
                }
                resumeAfterCancel = false
            }
            Button("End workout", role: .destructive, action: exit)
        } message: {
            Text("Are you sure you want to end the workout?")
        }
        .task {
            playback.tick(at: ProcessInfo.processInfo.systemUptime)
            if soundEnabled, let cue = WorkoutCue.start(restBlocks: restBlocks) {
                WorkoutSound.play(cue)
            }
            while !Task.isCancelled && !playback.finished {
                do { try await Task.sleep(nanoseconds: 50_000_000) } catch { return }
                let now = ProcessInfo.processInfo.systemUptime
                var updated = playback
                updated.tick(at: now)
                if soundEnabled, let cue = WorkoutCue.transition(from: playback, to: updated, restBlocks: restBlocks) {
                    WorkoutSound.play(cue)
                }
                if updated.index != playback.index {
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                        playback = updated
                    }
                } else {
                    playback = updated
                }
            }
        }
        .onDisappear { WorkoutSound.stop() }
    }

    private func requestExit() {
        if playback.finished {
            exit()
            return
        }
        resumeAfterCancel = !playback.paused
        if resumeAfterCancel {
            playback.togglePause(at: ProcessInfo.processInfo.systemUptime)
        }
        if playback.finished {
            exit()
            return
        }
        WorkoutSound.stop()
        confirmEnd = true
    }

    private func title(_ item: TimedWorkoutBlock) -> String { item.block.localizedTitle }

    private func color(_ item: TimedWorkoutBlock) -> Color {
        switch item.block {
        case .exercise, .combination: c.accent
        case .rest: Palette.color(c.dark ? 0x80A8CE : 0x426D97)
        }
    }

    private func duration(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    private func activeCard(_ item: TimedWorkoutBlock, viewportHeight: CGFloat) -> some View {
        let elapsed = max(0, Double(item.seconds) - playback.remaining)
        let sample = item.block.animation(at: elapsed)
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Text(sample.map { NSLocalizedString($0.exercise.title, comment: "") } ?? title(item))
                    .font(.system(size: 23, weight: .semibold))
                    .foregroundStyle(c.ink)
                    .lineLimit(2)
                    .accessibilityAddTraits(.isHeader)
                if let sample {
                    ExerciseDifficultyBadge(difficulty: sample.exercise.difficulty, colors: c)
                }
            }
            if item.block.exercises.count > 1 {
                // The composition does not change as the active movement cycles.
                // Wrap complete names so even long combinations remain readable.
                WorkoutExerciseNames(exercises: item.block.exercises, colors: c, compact: true)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(c.secondary)
            }
            HStack(spacing: 18) {
                ZStack {
                    if let sample {
                        FramePlayer(sequence: sample.exercise.sequence, elapsed: sample.elapsed)
                            .id(sample.exercise)
                            .transition(.opacity)
                    } else {
                        Image(systemName: "pause.circle")
                            .font(.system(size: 60, weight: .light))
                            .foregroundStyle(color(item))
                    }
                }
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.12), value: sample?.exercise)
                .frame(maxWidth: .infinity)
                .frame(height: viewportHeight < 340 ? 108 : 150)
                .background(Palette.color(0x222222), in: RoundedRectangle(cornerRadius: 6))
                Text(duration(playback.seconds))
                    .font(.system(size: 60, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(color(item))
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .frame(maxWidth: .infinity)
            }
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(c.line)
                    Capsule().fill(color(item))
                        .frame(width: geometry.size.width * min(1, max(0, playback.remaining / Double(max(1, item.seconds)))))
                }
            }
            .frame(height: 5)
            .accessibilityHidden(true)
        }
        .padding(18)
        .background(c.panel, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(color(item), lineWidth: 1.5))
    }

    private func queuedCard(_ item: TimedWorkoutBlock, isNext: Bool) -> some View {
        HStack(spacing: 12) {
            Capsule().fill(color(item)).frame(width: 4, height: 30)
            VStack(alignment: .leading, spacing: 4) {
                if isNext {
                    Text("Up next")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(c.secondary)
                }
                Group {
                    if item.block.exercises.isEmpty {
                        Text(title(item))
                    } else {
                        WorkoutExerciseNames(exercises: item.block.exercises, colors: c)
                    }
                }
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(c.ink)
            }
            Spacer()
            Text(duration(item.seconds))
                .font(.system(size: 17, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(c.secondary)
        }
        .padding(13)
        .background(c.panel, in: RoundedRectangle(cornerRadius: 6))
        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(c.line, lineWidth: 1))
    }
}
