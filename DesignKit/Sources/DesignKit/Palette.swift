import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Neutral surfaces, light and dark.
/// Text uses the system's `.primary`, `.secondary` and `.tertiary`.
public extension Color {
    /// The content side of a window: a shade darker than the sidebar.
    static var kitContent: Color { .kitDynamic(light: 0xF5F5F7, dark: 0x1E1E1F) }
    /// Groups and cards that sit on the content side.
    static var kitSurface: Color { .kitDynamic(light: 0xFFFFFF, dark: 0x2A2A2C) }
    static var kitSeparator: Color { .kitDynamic(light: 0x000000, lightAlpha: 0.08, dark: 0xFFFFFF, darkAlpha: 0.08) }
    /// A soft upper edge on the shell's inner panel: near-white in light mode, subtle in dark.
    static var kitPanelHighlight: Color { .kitDynamic(light: 0xFFFFFF, lightAlpha: 0.95, dark: 0xFFFFFF, darkAlpha: 0.07) }
    /// Lines between columns. Stronger in light mode, where a light grey meets a light grey.
    static var kitDivider: Color { .kitDynamic(light: 0x000000, lightAlpha: 0.28, dark: 0xFFFFFF, darkAlpha: 0.12) }
    static var kitSelection: Color { .kitDynamic(light: 0x000000, lightAlpha: 0.07, dark: 0xFFFFFF, darkAlpha: 0.14) }
    static var kitHover: Color { .kitDynamic(light: 0x000000, lightAlpha: 0.045, dark: 0xFFFFFF, darkAlpha: 0.06) }
    /// Neutral icon tiles and key caps.
    static var kitTile: Color { .kitDynamic(light: 0x000000, lightAlpha: 0.055, dark: 0xFFFFFF, darkAlpha: 0.08) }
    /// The tint laid over a frosted sidebar.
    static var kitSidebarTint: Color { .kitDynamic(light: 0xFFFFFF, lightAlpha: 0.32, dark: 0x2C2C30, darkAlpha: 0.28) }
    /// Fields placed on glass.
    static var kitField: Color { .kitDynamic(light: 0xFFFFFF, lightAlpha: 0.6, dark: 0x000000, darkAlpha: 0.25) }
    /// The one solid, prominent colour: near black in light mode, near white in dark mode.
    static var kitInk: Color { .kitDynamic(light: 0x1D1D1F, dark: 0xECECEE) }
    /// Buttons and selects: a raised surface with a hairline border.
    static var kitRaised: Color { .kitDynamic(light: 0xFFFFFF, dark: 0x353538) }
    static var kitBorder: Color { .kitDynamic(light: 0x000000, lightAlpha: 0.13, dark: 0xFFFFFF, darkAlpha: 0.14) }
    /// The small shadow under raised controls; none in dark mode.
    static var kitRaisedShadow: Color { .kitDynamic(light: 0x000000, lightAlpha: 0.1, dark: 0x000000, darkAlpha: 0) }
    static var kitOnInk: Color { .kitDynamic(light: 0xFFFFFF, dark: 0x1D1D1F) }
    /// Errors: the red of an error icon, and of a short inline error line.
    static var kitErrorText: Color { .kitDynamic(light: 0xC4271C, dark: 0xFF6B61) }
    /// Warnings colour only their icon: a bright yellow, a touch deeper in light mode to read on white.
    static var kitWarningIcon: Color { .kitDynamic(light: 0xF2A900, dark: 0xFFD60A) }
    /// Connected or healthy status marks: a clear green, slightly deeper in light mode.
    static var kitSuccessIcon: Color { .kitDynamic(light: 0x248A3D, dark: 0x30D158) }

    static func kitDynamic(light: UInt32, lightAlpha: Double = 1, dark: UInt32, darkAlpha: Double = 1) -> Color {
        func components(_ isDark: Bool) -> (CGFloat, CGFloat, CGFloat, CGFloat) {
            let hex = isDark ? dark : light
            return (CGFloat((hex >> 16) & 0xFF) / 255, CGFloat((hex >> 8) & 0xFF) / 255, CGFloat(hex & 0xFF) / 255,
                    isDark ? darkAlpha : lightAlpha)
        }
        #if os(macOS)
        return Color(nsColor: NSColor(name: nil) { appearance in
            let (r, g, b, a) = components(appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua)
            return NSColor(srgbRed: r, green: g, blue: b, alpha: a)
        })
        #else
        return Color(uiColor: UIColor { traits in
            let (r, g, b, a) = components(traits.userInterfaceStyle == .dark)
            return UIColor(red: r, green: g, blue: b, alpha: a)
        })
        #endif
    }
}
