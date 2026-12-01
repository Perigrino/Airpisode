import SwiftUI
import AppKit

/// App-wide design tokens.
///
/// One adaptive palette for light and dark, so the app follows the system instead of
/// forcing a theme. Content surfaces are flat; glass is reserved for the sidebar and
/// toolbar, which AppKit draws. See `docs/DESIGN.md` for the table.
enum Theme {
    // MARK: - Palette

    /// Page canvas behind scrolling content.
    static let background = dynamic(
        light: NSColor(srgbRed: 0.961, green: 0.961, blue: 0.969, alpha: 1),
        dark: NSColor(srgbRed: 0.055, green: 0.055, blue: 0.067, alpha: 1)
    )

    /// Card surface — one step above the canvas.
    static let card = dynamic(
        light: NSColor.white,
        dark: NSColor(srgbRed: 0.110, green: 0.110, blue: 0.129, alpha: 1)
    )

    /// Low-emphasis fill for chips, fields, and countdown rails.
    static let chip = dynamic(
        light: NSColor(white: 0, alpha: 0.055),
        dark: NSColor(white: 1, alpha: 0.075)
    )

    /// 1 pt border around cards and fields.
    static let hairline = dynamic(
        light: NSColor(white: 0, alpha: 0.09),
        dark: NSColor(white: 1, alpha: 0.09)
    )

    /// Accent for text, symbols, and selection.
    static let accent = dynamic(
        light: NSColor(srgbRed: 0.357, green: 0.204, blue: 0.769, alpha: 1),
        dark: NSColor(srgbRed: 0.706, green: 0.612, blue: 1.0, alpha: 1)
    )

    /// Accent for filled controls. Deep enough for white text in both appearances.
    static let accentFill = dynamic(
        light: NSColor(srgbRed: 0.427, green: 0.247, blue: 0.820, alpha: 1),
        dark: NSColor(srgbRed: 0.486, green: 0.361, blue: 0.878, alpha: 1)
    )

    static let accentSecondary = dynamic(
        light: NSColor(srgbRed: 0.784, green: 0.271, blue: 0.722, alpha: 1),
        dark: NSColor(srgbRed: 0.914, green: 0.478, blue: 0.843, alpha: 1)
    )

    static let onAccent = Color.white

    /// Brand gradient: the app mark and nothing else.
    static let gradient = LinearGradient(
        colors: [accentFill, accentSecondary],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: - Festive decorative tokens (Dec 1 – Jan 6)

    /// Snow flake color. Light mode uses a darker blue-gray plus a faint white halo
    /// so flakes stay visible on the light canvas and white cards (§4.2).
    private static let snowDark = NSColor(srgbRed: 0.933, green: 0.953, blue: 1.0, alpha: 1)   // #EEF3FF
    private static let snowLight = NSColor(srgbRed: 0.353, green: 0.435, blue: 0.612, alpha: 1) // #5A6F9C

    static var snowColor: Color { dynamic(light: snowLight, dark: snowDark) }
    /// Light-mode opacity multiplier so the darker flake reads at the same weight (§4.2).
    static var snowOpacityScale: Double { 1.55 }

    /// Warm interior glow at the top-right of a surface (§4.1). Never animated.
    static var festiveGlowColor: Color {
        dynamic(
            light: NSColor(srgbRed: 1.0, green: 0.706, blue: 0.353, alpha: 0.13),  // rgba(255,180,90,.13)
            dark:  NSColor(srgbRed: 1.0, green: 0.784, blue: 0.471, alpha: 0.20)   // rgba(255,200,120,.20)
        )
    }

    /// Bulb palette for the light garland (§4.3), in order.
    static let festiveBulbColors: [Color] = [
        Color(red: 1.0, green: 0.824, blue: 0.478),  // #FFD27A
        Color(red: 1.0, green: 0.604, blue: 0.463),  // #FF9A76
        Color(red: 1.0, green: 0.945, blue: 0.839),  // #FFF1D6
        Color(red: 0.914, green: 0.384, blue: 0.184),// #E9622F
        Color(red: 1.0, green: 0.773, blue: 0.420),  // #FFC46B
    ]

    /// Gold star / trim accent for garland + trees (§4.3, §4.4).
    static var festiveGold: Color {
        dynamic(
            light: NSColor(srgbRed: 0.851, green: 0.608, blue: 0.0, alpha: 1),    // #D99B00
            dark:  NSColor(srgbRed: 1.0, green: 0.824, blue: 0.478, alpha: 0.42)  // rgba(255,196,120,.42)
        )
    }

    /// Garland strand accent (the warm orange wire) (§4.3).
    static var festiveGarlandStrand: Color {
        Color(red: 0.914, green: 0.384, blue: 0.184).opacity(0.42)  // rgba(233,98,47,.42)
    }

    /// Tree foliage + trunk + star for the two corner trees (§4.4).
    static var treeFoliage: Color {
        dynamic(
            light: NSColor(srgbRed: 0.169, green: 0.373, blue: 0.278, alpha: 1),  // #2B5F47
            dark:  NSColor(srgbRed: 0.184, green: 0.420, blue: 0.310, alpha: 1)   // #2F6B4F
        )
    }
    static var treeTrunk: Color {
        dynamic(
            light: NSColor(srgbRed: 0.420, green: 0.290, blue: 0.188, alpha: 1),  // #6B4A30
            dark:  NSColor(srgbRed: 0.416, green: 0.271, blue: 0.173, alpha: 1)   // #6A452C
        )
    }
    static var treeStar: Color {
        dynamic(
            light: NSColor(srgbRed: 0.851, green: 0.608, blue: 0.0, alpha: 1),    // #D99B00
            dark:  NSColor(srgbRed: 1.0, green: 0.824, blue: 0.478, alpha: 1)     // #FFD27A
        )
    }

    /// Snowbank along the bottom edge of the launch surface (§4.5).
    static var snowbankColor: Color {
        dynamic(
            light: NSColor(srgbRed: 0.353, green: 0.435, blue: 0.612, alpha: 0.14),  // rgba(90,111,156,.14)
            dark:  NSColor(srgbRed: 1.0, green: 1.0, blue: 1.0, alpha: 0.18)          // rgba(255,255,255,.18)
        )
    }

    // MARK: - Metrics

    enum Space {
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 28
    }

    enum Radius {
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
    }

    // MARK: - Surfaces

    /// Page canvas: the adaptive background with two barely-there accent glows so a
    /// large window does not read as a flat void. Works in both appearances.
    static var canvas: some View {
        ZStack {
            background
            RadialGradient(
                colors: [accent.opacity(0.055), .clear],
                center: UnitPoint(x: 0.08, y: -0.10), startRadius: 0, endRadius: 620
            )
            RadialGradient(
                colors: [accentSecondary.opacity(0.04), .clear],
                center: UnitPoint(x: 1.05, y: 1.10), startRadius: 0, endRadius: 700
            )
        }
    }

    /// Flat card surface with a hairline. No glass: content is not chrome.
    static func cardBackground(cornerRadius: CGFloat = Radius.l) -> some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(card)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(hairline, lineWidth: 1)
            )
    }

    static var posterPlaceholder: some View {
        chip
    }

    // MARK: - Helpers

    private static func dynamic(light: NSColor, dark: NSColor) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
        })
    }
}

/// Page canvas: adaptive background behind scroll content.
struct ScreenBackground: ViewModifier {
    @Environment(\.festiveLayerActive) private var festiveActive

    func body(content: Content) -> some View {
        ZStack {
            Theme.canvas.ignoresSafeArea()
            if festiveActive {
                FestiveBackdrop(surface: .main, active: true)
                    .ignoresSafeArea()
            }
            content
        }
        .animation(.easeInOut(duration: 0.35), value: festiveActive)
    }
}

extension View {
    func screenBackground() -> some View { modifier(ScreenBackground()) }
}
