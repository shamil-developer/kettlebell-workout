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
                    .font(.system(size: PlaybackDesign.headerTitle, weight: .semibold))
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if !playback.finished {
                    Text("\(playback.index + 1) / \(workout.blocks.count)")
                        .font(.system(size: PlaybackDesign.headerProgress, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(c.secondary)
                }
            }
            .padding(.horizontal, PlaybackDesign.chromeHorizontalPadding)
            .padding(.vertical, PlaybackDesign.headerVerticalPadding)
            Rectangle().fill(c.line).frame(height: 1).accessibilityHidden(true)

            if playback.finished {
                VStack(spacing: PlaybackDesign.completionSpacing) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: PlaybackDesign.completionIcon, weight: .light))
                        .foregroundStyle(c.accent)
                    Text("Workout complete")
                        .font(.system(size: PlaybackDesign.completionTitle, weight: .semibold))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                GeometryReader { viewport in
                    let layout = PlaybackLayout(viewport: viewport.size)
                    ScrollViewReader { proxy in
                        ScrollView {
                            VStack(spacing: layout.spacing) {
                                ForEach(Array(workout.blocks.enumerated()).filter { $0.offset >= playback.index }, id: \.element.id) { index, item in
                                    if index == playback.index {
                                        activeCard(item, layout: layout)
                                            .id(item.id)
                                    } else {
                                        queuedCard(item, isNext: index == playback.index + 1, layout: layout)
                                            .id(item.id)
                                    }
                                }
                            }
                            .frame(maxWidth: PlaybackDesign.maxContentWidth)
                            .padding(layout.outerPadding)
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
                        .font(.system(size: PlaybackDesign.controlFont, weight: .medium))
                        .padding(.horizontal, PlaybackDesign.secondaryControlPadding)
                        .frame(height: PlaybackDesign.controlHeight)
                        .background(c.panel, in: RoundedRectangle(cornerRadius: PlaybackDesign.cornerRadius))
                        .overlay(RoundedRectangle(cornerRadius: PlaybackDesign.cornerRadius).strokeBorder(c.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
                Spacer()
                if !playback.finished {
                    Button {
                        soundEnabled.toggle()
                        if !soundEnabled { WorkoutSound.stop() }
                    } label: {
                        Image(systemName: soundEnabled ? "speaker.wave.2" : "speaker.slash")
                            .font(.system(size: PlaybackDesign.soundIconSize, weight: .medium))
                            .foregroundStyle(soundEnabled ? c.ink : c.secondary)
                            .frame(width: PlaybackDesign.soundControlWidth, height: PlaybackDesign.controlHeight)
                            .background(c.panel, in: RoundedRectangle(cornerRadius: PlaybackDesign.cornerRadius))
                            .overlay(RoundedRectangle(cornerRadius: PlaybackDesign.cornerRadius).strokeBorder(c.line, lineWidth: 1))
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
                            .font(.system(size: PlaybackDesign.controlFont, weight: .semibold))
                            .foregroundStyle(Palette.color(0x191919))
                            .padding(.horizontal, PlaybackDesign.primaryControlPadding)
                            .frame(height: PlaybackDesign.controlHeight)
                            .background(c.accent, in: RoundedRectangle(cornerRadius: PlaybackDesign.cornerRadius))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, PlaybackDesign.chromeHorizontalPadding)
            .padding(.vertical, PlaybackDesign.footerVerticalPadding)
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

    private func activeCard(_ item: TimedWorkoutBlock, layout: PlaybackLayout) -> some View {
        let elapsed = max(0, Double(item.seconds) - playback.remaining)
        let sample = item.block.animation(at: elapsed)
        return VStack(alignment: .leading, spacing: layout.spacing) {
            HStack(spacing: PlaybackDesign.titleIndicatorSpacing) {
                Text(sample.map { NSLocalizedString($0.exercise.title, comment: "") } ?? title(item))
                    .font(.system(size: layout.titleSize, weight: .bold))
                    .foregroundStyle(c.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(PlaybackDesign.minimumTitleScale)
                    .accessibilityAddTraits(.isHeader)
                if let sample {
                    ExerciseIndicators(exercise: sample.exercise, colors: c)
                }
            }
            if item.block.exercises.count > 1 {
                // The composition does not change as the active movement cycles.
                // Wrap complete names so even long combinations remain readable.
                WorkoutExerciseNames(exercises: item.block.exercises, colors: c, compact: true)
                    .font(.system(size: layout.combinationFont, weight: .medium))
                    .foregroundStyle(c.secondary)
            }
            HStack(spacing: layout.spacing) {
                ZStack {
                    if let sample {
                        FramePlayer(sequence: sample.exercise.sequence, elapsed: sample.elapsed)
                            .id(sample.exercise)
                            .transition(.opacity)
                    } else {
                        Image(systemName: "pause.circle")
                            .font(.system(size: layout.restIconSize, weight: .light))
                            .foregroundStyle(color(item))
                    }
                }
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.12), value: sample?.exercise)
                .frame(maxWidth: .infinity)
                .frame(height: layout.artHeight)
                .background(Palette.color(0x222222), in: RoundedRectangle(cornerRadius: PlaybackDesign.cornerRadius))
                Text(duration(playback.seconds))
                    .font(.system(size: layout.timerSize, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(color(item))
                    .lineLimit(1)
                    .minimumScaleFactor(PlaybackDesign.minimumTimerScale)
                    .frame(maxWidth: .infinity)
            }
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(c.line)
                    Capsule().fill(color(item))
                        .frame(width: geometry.size.width * min(1, max(0, playback.remaining / Double(max(1, item.seconds)))))
                }
            }
            .frame(height: layout.progressHeight)
            .accessibilityHidden(true)
        }
        .padding(layout.cardPadding)
        .background(c.panel, in: RoundedRectangle(cornerRadius: PlaybackDesign.activeCornerRadius))
        .overlay(RoundedRectangle(cornerRadius: PlaybackDesign.activeCornerRadius).strokeBorder(color(item), lineWidth: PlaybackDesign.activeBorderWidth))
    }

    private func queuedCard(_ item: TimedWorkoutBlock, isNext: Bool, layout: PlaybackLayout) -> some View {
        HStack(spacing: PlaybackDesign.queuedSpacing) {
            Capsule().fill(color(item)).frame(width: PlaybackDesign.queuedStripeWidth, height: PlaybackDesign.queuedStripeHeight)
            VStack(alignment: .leading, spacing: PlaybackDesign.queuedLabelSpacing) {
                if isNext {
                    Text("Up next")
                        .font(.system(size: layout.nextLabelSize, weight: .semibold))
                        .foregroundStyle(c.secondary)
                }
                Group {
                    if item.block.exercises.isEmpty {
                        Text(title(item))
                    } else {
                        WorkoutExerciseNames(exercises: item.block.exercises, colors: c)
                    }
                }
                .font(.system(size: isNext ? layout.nextSize : PlaybackDesign.queuedFont, weight: .semibold))
                .foregroundStyle(c.ink)
            }
            Spacer()
            Text(duration(item.seconds))
                .font(.system(size: isNext ? layout.nextTimeSize : PlaybackDesign.queuedTimerFont, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(c.secondary)
        }
        .padding(layout.queuedPadding)
        .background(c.panel, in: RoundedRectangle(cornerRadius: PlaybackDesign.cornerRadius))
        .overlay(RoundedRectangle(cornerRadius: PlaybackDesign.cornerRadius).strokeBorder(c.line, lineWidth: 1))
    }
}
