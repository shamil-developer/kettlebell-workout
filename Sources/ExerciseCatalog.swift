import SwiftUI

private struct CatalogColors {
    let dark: Bool
    var canvas: Color { Palette.color(dark ? 0x191919 : 0xF4F3EF) }
    var ink: Color { Palette.color(dark ? 0xF4F3EF : 0x191919) }
    var secondary: Color { Palette.color(dark ? 0xBDBCB6 : 0x454545) }
    var line: Color { Palette.color(dark ? 0x424242 : 0xCDCCC6) }
    var panel: Color { Palette.color(dark ? 0x222222 : 0xE9E8E3) }
    var accent: Color { Palette.color(0xE95C25) }
}

struct ExerciseCatalogView: View {
    @Environment(\.colorScheme) private var scheme
    let openSwing: () -> Void
    private var c: CatalogColors { CatalogColors(dark: scheme == .dark) }

    var body: some View {
        VStack(spacing: 0) {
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
                    Button(action: openSwing) {
                        HStack(spacing: 20) {
                            if let image = FramePlayer.artwork(folder: "kettlebell-swing", name: "frame-1") {
                                Image(nsImage: image)
                                    .resizable()
                                    .scaledToFit()
                                    .padding(8)
                                    .frame(width: 116, height: 116)
                                    .background(Palette.color(0x222222))
                                    .accessibilityHidden(true)
                            }
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Kettlebell swing")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(c.ink)
                                Text("Two-handed")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(c.secondary)
                                Text("A powerful hip hinge for full-body conditioning.")
                                    .font(.system(size: 14))
                                    .foregroundStyle(c.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 8)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(c.secondary)
                                .accessibilityHidden(true)
                        }
                        .padding(.vertical, 4)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Rectangle().fill(c.line).frame(height: 1).accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(32)
            }
            CatalogFooter(colors: c)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(c.canvas)
    }
}

struct SwingDetailView: View {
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
                        Text("KETTLEBELL SWING")
                            .font(.system(size: 32, weight: .heavy))
                            .foregroundStyle(c.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text("Two-handed · Hip hinge · Conditioning")
                            .font(.system(size: 15))
                            .foregroundStyle(c.secondary)
                    }
                    FramePlayer(sequence: .swing)
                        .frame(height: 260)
                        .frame(maxWidth: .infinity)
                        .background(Palette.color(0x222222))
                    Link("Artwork: Everkinetic / Bryl Lim · CC BY-SA 4.0",
                         destination: URL(string: "https://bryllim.github.io/workout-guide/exercises/kettlebell-swing/")!)
                        .font(.system(size: 11))
                        .foregroundStyle(c.secondary)

                    Text("Technique")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(c.ink)
                        .accessibilityAddTraits(.isHeader)
                    instruction("01", "Set up", "Stand with feet about shoulder-width apart. Grip the bell with both hands and send the hips back with a neutral spine.")
                    instruction("02", "Drive", "Extend the hips and knees. Let the bell rise to chest or shoulder height from the hip drive, not an arm lift.")
                    instruction("03", "Return", "Allow the bell to fall, then hinge at the hips as it passes between the legs. Keep the movement controlled.")
                    Text("Learn the hip hinge with a manageable weight before practicing the swing. The frame loop is a simplified movement demonstration, not a prescribed training cadence.")
                        .font(.system(size: 13))
                        .foregroundStyle(c.secondary)
                    Link("Technique reference: American Council on Exercise",
                         destination: URL(string: "https://www.acefitness.org/continuing-education/certified/january-2025/8788/the-ace-do-it-better-series-the-two-handed-kettlebell-swing/")!)
                        .font(.system(size: 12))
                        .foregroundStyle(c.ink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(32)
            }
            CatalogFooter(colors: c)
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

private struct CatalogFooter: View {
    let colors: CatalogColors
    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(colors.line).frame(height: 1).accessibilityHidden(true)
            HStack {
                Text("Kettlebell Workout")
                Spacer()
            }
            .font(.system(size: 12))
            .foregroundStyle(colors.secondary)
            .padding(.horizontal, 32)
            .frame(height: 50)
        }
    }
}
