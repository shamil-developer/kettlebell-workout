import SwiftUI

/// Three ascending bars communicate the level by position as well as color.
/// The inactive bars are neutral; only the matching difficulty is highlighted.
struct ExerciseDifficultyBadge: View {
    let difficulty: ExerciseDifficulty
    let colors: CatalogColors
    var compact = false

    private var activeColor: Color {
        switch difficulty {
        case .beginner: Palette.color(colors.dark ? 0x67C68C : 0x287D49)
        case .intermediate: Palette.color(colors.dark ? 0xECC260 : 0x9A6600)
        case .advanced: Palette.color(colors.dark ? 0xEE7777 : 0xB83A3A)
        }
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(Array(ExerciseDifficulty.allCases.enumerated()), id: \.element) { index, level in
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(difficulty == level ? activeColor : colors.line)
                    .frame(width: compact ? 3 : 4,
                           height: CGFloat(compact ? 5 + index * 4 : 6 + index * 5))
            }
        }
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(LocalizedStringKey(difficulty.title)))
        .help(Text(LocalizedStringKey(difficulty.title)))
    }
}

/// Compact icon-only tags, with independent accessible labels and tooltips.
struct ExerciseTagsBadge: View {
    let tags: [ExerciseTag]
    let colors: CatalogColors
    var compact = false

    var body: some View {
        HStack(spacing: 4) {
            ForEach(tags) { tag in
                Image(systemName: tag.symbol)
                    .font(.system(size: compact ? 10 : 13, weight: .medium))
                    .foregroundStyle(Palette.color(colors.dark ? tag.darkColor : tag.lightColor))
                    .accessibilityLabel(Text(LocalizedStringKey(tag.title)))
                    .help(Text(LocalizedStringKey(tag.title)))
            }
        }
        .fixedSize()
    }
}

/// Keeps the icon distinct from the difficulty bars and avoids empty spacing.
struct ExerciseIndicators: View {
    let exercise: Exercise
    let colors: CatalogColors
    var compact = false

    var body: some View {
        HStack(spacing: compact ? 3 : 7) {
            if !exercise.tags.isEmpty {
                ExerciseTagsBadge(tags: exercise.tags, colors: colors, compact: compact)
            }
            ExerciseDifficultyBadge(difficulty: exercise.difficulty, colors: colors, compact: compact)
        }
        .fixedSize()
    }
}

/// Displays each movement in a combination with its own badge and its original
/// position. Tokens wrap as necessary instead of truncating names or displacing
/// the independently sized duration control.
struct WorkoutExerciseNames: View {
    let exercises: [Exercise]
    let colors: CatalogColors
    var compact = false

    var body: some View {
        ExerciseNameFlow(spacing: 6) {
            ForEach(Array(exercises.enumerated()), id: \.offset) { index, exercise in
                HStack(spacing: 5) {
                    if index > 0 {
                        Text("+")
                            .foregroundStyle(colors.secondary)
                            .accessibilityHidden(true)
                    }
                    ExerciseIndicators(exercise: exercise, colors: colors, compact: compact)
                    Text(LocalizedStringKey(exercise.title))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

private struct ExerciseNameFlow: Layout {
    let spacing: CGFloat

    private func rows(width: CGFloat, subviews: Subviews) -> [(CGPoint, CGSize)] {
        var result: [(CGPoint, CGSize)] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for view in subviews {
            let ideal = view.sizeThatFits(.unspecified)
            let size = view.sizeThatFits(ProposedViewSize(width: min(width, ideal.width), height: nil))
            if x > 0 && x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            result.append((CGPoint(x: x, y: y), size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return result
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = max(1, proposal.width ?? .greatestFiniteMagnitude)
        let placed = rows(width: width, subviews: subviews)
        return CGSize(width: placed.map { $0.0.x + $0.1.width }.max() ?? 0,
                      height: placed.map { $0.0.y + $0.1.height }.max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (view, pair) in zip(subviews, rows(width: max(1, bounds.width), subviews: subviews)) {
            view.place(at: CGPoint(x: bounds.minX + pair.0.x, y: bounds.minY + pair.0.y),
                       anchor: .topLeading, proposal: ProposedViewSize(pair.1))
        }
    }
}
