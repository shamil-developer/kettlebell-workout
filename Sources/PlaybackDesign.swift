import Foundation

/// Playback-specific design tokens. Adjust the scales here rather than in
/// individual SwiftUI views; catalog and workout editor typography stay intact.
enum PlaybackDesign {
    static let maxContentWidth: CGFloat = 1320
    static let compactViewportHeight: CGFloat = 350

    static let headerTitle: CGFloat = 24
    static let headerProgress: CGFloat = 18
    static let chromeHorizontalPadding: CGFloat = 28
    static let headerVerticalPadding: CGFloat = 18
    static let footerVerticalPadding: CGFloat = 12
    static let controlFont: CGFloat = 16
    static let controlHeight: CGFloat = 38
    static let soundIconSize: CGFloat = 17
    static let soundControlWidth: CGFloat = 42
    static let primaryControlPadding: CGFloat = 18
    static let secondaryControlPadding: CGFloat = 14

    static let cornerRadius: CGFloat = 6
    static let activeCornerRadius: CGFloat = 8
    static let activeBorderWidth: CGFloat = 1.5
    static let titleIndicatorSpacing: CGFloat = 10
    static let queuedSpacing: CGFloat = 12
    static let queuedLabelSpacing: CGFloat = 4
    static let queuedStripeWidth: CGFloat = 4
    static let queuedStripeHeight: CGFloat = 30
    static let queuedFont: CGFloat = 17
    static let queuedTimerFont: CGFloat = 19
    static let completionIcon: CGFloat = 86
    static let completionTitle: CGFloat = 34
    static let completionSpacing: CGFloat = 15

    static let minimumTitleScale: CGFloat = 0.7
    static let minimumTimerScale: CGFloat = 0.65
    static let minimumArtHeight: CGFloat = 100
    static let maximumArtHeight: CGFloat = 430
    static let artWidthFraction: CGFloat = 0.44
    static let artReservedHeight: CGFloat = 240
    static let compactArtReservedHeight: CGFloat = 198
    static let restIconFraction: CGFloat = 0.45
    static let minimumTimerSize: CGFloat = 74
    static let maximumTimerSize: CGFloat = 210
    static let timerHeightFraction: CGFloat = 0.32
    static let timerWidthFraction: CGFloat = 0.145
    static let minimumTitleSize: CGFloat = 32
    static let maximumTitleSize: CGFloat = 46
    static let titleHeightFraction: CGFloat = 0.066
    static let minimumNextSize: CGFloat = 22
    static let maximumNextSize: CGFloat = 30
    static let nextHeightFraction: CGFloat = 0.045

    struct Density {
        let spacing: CGFloat
        let outerPadding: CGFloat
        let cardPadding: CGFloat
        let combinationFont: CGFloat
        let progressHeight: CGFloat
        let nextLabelSize: CGFloat
        let queuedPadding: CGFloat
    }

    static let compact = Density(spacing: 8, outerPadding: 10, cardPadding: 12,
        combinationFont: 12, progressHeight: 5, nextLabelSize: 13, queuedPadding: 10)
    static let regular = Density(spacing: 14, outerPadding: 18, cardPadding: 20,
        combinationFont: 16, progressHeight: 8, nextLabelSize: 16, queuedPadding: 15)
    static let compactTitle: CGFloat = 25
    static let compactNext: CGFloat = 18
    static let nextTimeOffset: CGFloat = 2
}

/// Viewport-driven sizing with reserved space for the progress bar and next
/// block. Scroll remains available for long names and large combinations.
struct PlaybackLayout {
    let viewport: CGSize
    private typealias D = PlaybackDesign

    var compact: Bool { viewport.height < D.compactViewportHeight }
    private var density: D.Density { compact ? D.compact : D.regular }
    var spacing: CGFloat { density.spacing }
    var outerPadding: CGFloat { density.outerPadding }
    var cardPadding: CGFloat { density.cardPadding }
    var combinationFont: CGFloat { density.combinationFont }
    var progressHeight: CGFloat { density.progressHeight }
    var nextLabelSize: CGFloat { density.nextLabelSize }
    var queuedPadding: CGFloat { density.queuedPadding }
    var artHeight: CGFloat {
        max(D.minimumArtHeight, min(D.maximumArtHeight,
            viewport.height - (compact ? D.compactArtReservedHeight : D.artReservedHeight),
            viewport.width * D.artWidthFraction))
    }
    var restIconSize: CGFloat { artHeight * D.restIconFraction }
    var titleSize: CGFloat {
        compact ? D.compactTitle : min(D.maximumTitleSize, max(D.minimumTitleSize, viewport.height * D.titleHeightFraction))
    }
    var timerSize: CGFloat {
        min(D.maximumTimerSize, max(D.minimumTimerSize, viewport.height * D.timerHeightFraction), viewport.width * D.timerWidthFraction)
    }
    var nextSize: CGFloat {
        compact ? D.compactNext : min(D.maximumNextSize, max(D.minimumNextSize, viewport.height * D.nextHeightFraction))
    }
    var nextTimeSize: CGFloat { nextSize + D.nextTimeOffset }
}
