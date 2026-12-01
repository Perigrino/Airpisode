import SwiftUI

/// The quiet seasonal overlay from the Festive Layer spec (Dec 1 – Jan 6).
///
/// Decorative only: it never changes layout, never intercepts a click, and is hidden from
/// assistive technology. Snow and the warm glow sit *behind* content; the garlands and the
/// two corner trees sit *above* it but stay pointer-transparent.
enum FestiveSurface {
    case main
    case popover
    case splash

    /// Flake count before the surface factor is applied (§7).
    var snowCount: Int {
        switch self {
        case .main: return 55
        case .popover: return 30
        case .splash: return 39
        }
    }

    var topBulbs: Int {
        switch self {
        case .main: return 9
        case .popover: return 7
        case .splash: return 9
        }
    }

    var bottomBulbs: Int {
        switch self {
        case .main: return 11
        case .popover: return 7
        case .splash: return 9
        }
    }
}

// MARK: - Deterministic pseudorandom

/// One cheap, deterministic unit value per (flake, salt), so the scatter is stable across
/// redraws instead of reshuffling every frame (§7.1).
private func festiveUnit(_ index: Int, _ salt: Int) -> Double {
    var x = UInt64(bitPattern: Int64(index &* 374_761_393 &+ salt &* 668_265_263))
    x = (x ^ (x >> 13)) &* 1_274_126_177
    let mixed = x ^ (x >> 16)
    return Double(mixed % 10_000) / 10_000
}

// MARK: - Backdrop: warm glow + snow

/// Glow and snow. Applied behind content so cards stay fully legible.
struct FestiveBackdrop: View {
    let surface: FestiveSurface
    let active: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    private var factor: Double {
        switch surface {
        case .main: return 1
        case .popover: return 0.55
        case .splash: return 0.7
        }
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                glow
                snow(in: proxy.size)
            }
        }
        .opacity(active ? 1 : 0)
        .animation(.easeInOut(duration: 0.35), value: active)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// One radial gradient at the top trailing corner. Never animated (§4.1).
    private var glow: some View {
        RadialGradient(
            colors: [Theme.festiveGlowColor, .clear],
            center: UnitPoint(x: 0.88, y: -0.08),
            startRadius: 0,
            endRadius: 440
        )
    }

    private func snow(in size: CGSize) -> some View {
        let count = Int(Double(surface.snowCount) * factor)
        let light = colorScheme == .light
        let opacityScale = light ? Theme.snowOpacityScale : 1.0
        let halo = light

        if reduceMotion {
            return AnyView(
                Canvas { context, canvasSize in
                    drawFlakes(
                        context: &context, size: canvasSize, count: count,
                        time: 0, still: true, opacityScale: opacityScale, halo: halo
                    )
                }
            )
        }
        return AnyView(
            TimelineView(.animation(minimumInterval: 1.0 / 24.0, paused: !active)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                Canvas { context, canvasSize in
                    drawFlakes(
                        context: &context, size: canvasSize, count: count,
                        time: t, still: false, opacityScale: opacityScale, halo: halo
                    )
                }
            }
        )
    }

    private func drawFlakes(
        context: inout GraphicsContext,
        size: CGSize,
        count: Int,
        time: Double,
        still: Bool,
        opacityScale: Double,
        halo: Bool
    ) {
        guard size.width > 0, size.height > 0 else { return }
        for i in 0..<count {
            let duration = 9.0 + festiveUnit(i, 1) * 14.0
            let progress = still
                ? festiveUnit(i, 8)
                : ((time / duration) + festiveUnit(i, 8)).truncatingRemainder(dividingBy: 1)
            let baseX = festiveUnit(i, 2) * size.width
            let drift = (festiveUnit(i, 3) - 0.5) * 60.0
            let swayAmplitude = 3.0 + festiveUnit(i, 4) * 10.0
            let sway = still
                ? 0
                : sin((time / 12.57) * 2 * .pi + festiveUnit(i, 5) * 2 * .pi) * swayAmplitude
            let x = baseX + drift + sway
            let y = progress * (size.height + 24) - 12

            // Edge fade in/out across the first and last 8–10 % of the fall.
            let edge: Double
            if progress < 0.08 { edge = progress / 0.08 }
            else if progress > 0.9 { edge = (1 - progress) / 0.1 }
            else { edge = 1 }

            let diameter = 1.2 + festiveUnit(i, 6) * 2.6
            let opacity = (0.22 + festiveUnit(i, 7) * 0.5) * opacityScale * edge
            let rect = CGRect(x: x, y: y, width: diameter, height: diameter)

            if halo {
                let haloRect = rect.insetBy(dx: -0.8, dy: -0.8)
                context.fill(Path(ellipseIn: haloRect), with: .color(.white.opacity(opacity * 0.55)))
            }
            context.fill(Path(ellipseIn: rect), with: .color(Theme.snowColor.opacity(min(opacity, 1))))
        }
    }
}

// MARK: - Trim: garlands + corner trees

/// Garlands and the two corner trees. Sits above content but never takes a click.
struct FestiveTrim: View {
    let surface: FestiveSurface
    let active: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            garland(top: true)
                .frame(maxHeight: .infinity, alignment: .top)
            garland(top: false)
                .frame(maxHeight: .infinity, alignment: .bottom)
            trees
            if surface == .splash {
                snowbank
                    .frame(maxHeight: .infinity, alignment: .bottom)
            }
        }
        .opacity(active ? 1 : 0)
        .animation(.easeInOut(duration: 0.35), value: active)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: Garland

    private func garland(top: Bool) -> some View {
        let bulbs = top ? surface.topBulbs : surface.bottomBulbs
        return ZStack(alignment: top ? .top : .bottom) {
            // The warm wire.
            Rectangle()
                .fill(Theme.festiveGarlandStrand)
                .frame(height: 1)
                .padding(.horizontal, 14)
                .frame(maxHeight: .infinity, alignment: top ? .top : .bottom)
                .padding(.vertical, top ? 5 : 2)

            // One timeline ticks every bulb on this edge, instead of one per bulb.
            TimelineView(.animation(minimumInterval: 1.0 / 12.0, paused: reduceMotion || !active)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                HStack(spacing: 0) {
                    ForEach(0..<bulbs, id: \.self) { index in
                        Circle()
                            .fill(Theme.festiveBulbColors[index % Theme.festiveBulbColors.count])
                            .frame(width: 3, height: 3)
                            .opacity(bulbOpacity(index: index, time: t))
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 18)
                .frame(maxWidth: .infinity)
            }
            .frame(maxHeight: .infinity, alignment: top ? .top : .bottom)
            .padding(.vertical, top ? 2 : 0)
        }
        .frame(height: top ? 10 : 14)
    }

    private func bulbOpacity(index: Int, time: Double) -> Double {
        guard !reduceMotion else { return 0.6 }
        let phase = time * (1.2 + Double(index % 4) * 0.4) + Double(index)
        return 0.45 + 0.55 * ((sin(phase) + 1) / 2)
    }

    // MARK: Trees

    private var trees: some View {
        GeometryReader { _ in
            ZStack {
                switch surface {
                case .main:
                    FestiveTree()
                        .frame(width: 14, height: 20)
                        .opacity(0.36)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                        .padding(.trailing, 33)
                        .padding(.bottom, 4)
                    FestiveTree()
                        .frame(width: 22, height: 30)
                        .opacity(0.48)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                        .padding(.trailing, 14)
                        .padding(.bottom, 5)
                case .popover:
                    FestiveTree()
                        .frame(width: 15, height: 21)
                        .opacity(0.48)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                        .padding(.trailing, 10)
                        .padding(.bottom, 4)
                case .splash:
                    FestiveTree()
                        .frame(width: 30, height: 40)
                        .opacity(0.62)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                        .padding(.leading, 26)
                        .padding(.bottom, 6)
                    FestiveTree()
                        .frame(width: 22, height: 30)
                        .opacity(0.50)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                        .padding(.trailing, 30)
                        .padding(.bottom, 6)
                }
            }
        }
    }

    // MARK: Snowbank (splash only)

    private var snowbank: some View {
        Ellipse()
            .fill(Theme.snowbankColor)
            .frame(height: 34)
            .padding(.horizontal, -8)
            .offset(y: 8)
    }
}

// MARK: - Tree

/// The little corner tree: three tiers, a trunk, and a star, from the approved preview
/// (viewBox 24 × 32).
struct FestiveTree: View {
    var body: some View {
        Canvas { context, size in
            let sx = size.width / 24
            let sy = size.height / 32
            func p(_ x: Double, _ y: Double) -> CGPoint {
                CGPoint(x: x * sx, y: y * sy)
            }

            // Star.
            let star = CGRect(x: (12 - 1.5) * sx, y: (2.6 - 1.5) * sy,
                              width: 3 * sx, height: 3 * sy)
            context.fill(Path(ellipseIn: star), with: .color(Theme.treeStar))

            // Three foliage tiers.
            let tiers: [[(Double, Double)]] = [
                [(12, 4), (18.5, 13), (5.5, 13)],
                [(12, 10), (20.5, 21), (3.5, 21)],
                [(12, 17), (22.5, 29), (1.5, 29)],
            ]
            for tier in tiers {
                var path = Path()
                path.move(to: p(tier[0].0, tier[0].1))
                path.addLine(to: p(tier[1].0, tier[1].1))
                path.addLine(to: p(tier[2].0, tier[2].1))
                path.closeSubpath()
                context.fill(path, with: .color(Theme.treeFoliage))
            }

            // Trunk.
            let trunk = CGRect(x: 10.4 * sx, y: 29 * sy,
                               width: 3.2 * sx, height: 2.6 * sy)
            context.fill(Path(roundedRect: trunk, cornerRadius: 0.6 * sx),
                         with: .color(Theme.treeTrunk))
        }
    }
}

// MARK: - Modifier

/// Ambient festive state, read by `ScreenBackground` so pages do not each opt in.
private struct FestiveLayerActiveKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var festiveLayerActive: Bool {
        get { self[FestiveLayerActiveKey.self] }
        set { self[FestiveLayerActiveKey.self] = newValue }
    }
}

extension View {
    /// Adds the festive overlay to a surface. Pass `active` from `AppState.festiveActive`.
    func festiveOverlay(_ surface: FestiveSurface = .main, active: Bool) -> some View {
        self
            .background {
                FestiveBackdrop(surface: surface, active: active)
                    .ignoresSafeArea()
            }
            .overlay {
                FestiveTrim(surface: surface, active: active)
                    .ignoresSafeArea()
            }
    }

    /// Propagates the ambient festive flag down to `ScreenBackground`.
    func festiveLayerActive(_ active: Bool) -> some View {
        environment(\.festiveLayerActive, active)
    }
}
