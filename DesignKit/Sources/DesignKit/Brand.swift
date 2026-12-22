import SwiftUI

/// Shared product marks and app brand primitives for the DesignKit family.
/// Every app uses the neutral black/white/grey palette, with a distinct vector mark,
/// optional menu-bar glyph, and platform app icons.
public enum KitBrandApp: String, CaseIterable, Identifiable, Sendable {
    case vault
    case `operator`
    case annotator
    case spaces
    case treadmill
    case designkit

    public var id: String { rawValue }

    public var name: String {
        switch self {
        case .vault: "Vault"
        case .operator: "Operator"
        case .annotator: "Annotator"
        case .spaces: "Spaces"
        case .treadmill: "Treadmill"
        case .designkit: "DesignKit"
        }
    }

    public var tagline: String {
        switch self {
        case .vault: "Personal Vaultwarden client"
        case .operator: "Local voice & dictation"
        case .annotator: "Screen annotations for agents"
        case .spaces: "Project rooms across displays"
        case .treadmill: "Treadmill walks to Apple Health"
        case .designkit: "Shared design language for the family"
        }
    }

    public var platforms: [String] {
        switch self {
        case .vault: ["macOS", "iPad", "iPhone", "Browser Extension"]
        case .operator: ["macOS", "iPad", "iPhone", "iOS Keyboard", "Server Web"]
        case .annotator: ["macOS", "Browser Toolbar"]
        case .spaces: ["macOS", "CLI"]
        case .treadmill: ["macOS", "iPhone"]
        case .designkit: ["macOS"]
        }
    }

    public var hasMenuBar: Bool {
        true
    }

    public var hasIOS: Bool {
        switch self {
        case .vault, .operator, .treadmill: true
        case .annotator, .spaces, .designkit: false
        }
    }

    public var signatureMotif: String {
        switch self {
        case .vault: "Frosted lock screen & shield mark"
        case .operator: "Five symmetric bars & live 19-bar voice waveform"
        case .annotator: "Circular pencil mark, filled while annotating"
        case .spaces: "Layout mark & room arrangement cards"
        case .treadmill: "Belt fills while a walk records (placeholder mark)"
        case .designkit: "Filled circle with a wedge cut to the centre"
        }
    }
}

/// The supplied small-format product mark, tinted with the current foreground style.
public struct KitAppIcon: View {
    public let app: KitBrandApp
    public var size: CGFloat

    public init(_ app: KitBrandApp, size: CGFloat = 16) {
        self.app = app
        self.size = size
    }

    public var body: some View {
        Image("brand-\(app.rawValue)-sidebar", bundle: .module)
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
        .accessibilityLabel(app.name)
    }
}

/// Spaces' supplied menu bar glyph.
public struct SpacesMenuSymbol: View {
    public var size: CGFloat

    public init(size: CGFloat = 16) { self.size = size }

    public var body: some View {
        KitMenuBarIconView(.spaces, size: size)
    }
}

/// Renders the supplied product logo in the current foreground style.
public struct KitBrandMark: View {
    public let app: KitBrandApp
    public var size: CGFloat

    public init(_ app: KitBrandApp, size: CGFloat = 34) {
        self.app = app
        self.size = size
    }

    public var body: some View {
        Image(app == .vault ? "brand-vault-logo" : "brand-\(app.rawValue)-sidebar", bundle: .module)
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityLabel(app.name)
    }
}

/// Vault's supplied vector logo.
public struct VaultVectorMark: View {
    public init() {}
    public var body: some View {
        Image("brand-vault-logo", bundle: .module)
            .renderingMode(.template).resizable().scaledToFit()
            .accessibilityLabel("Vault")
    }
}

/// Operator's supplied five-bar vector logo.
public struct OperatorVectorMark: View {
    public init() {}
    public var body: some View {
        Image("brand-operator-sidebar", bundle: .module)
            .renderingMode(.template).resizable().scaledToFit()
            .accessibilityLabel("Operator")
    }
}

/// Annotator's supplied logo, or its active menu bar glyph while annotating.
public struct AnnotatorVectorMark: View {
    public var size: CGFloat
    public var annotating: Bool

    public init(size: CGFloat = 34, annotating: Bool = false) {
        self.size = size
        self.annotating = annotating
    }

    public var body: some View {
        if annotating {
            KitMenuBarIconView(.annotator, variant: .active, size: size)
        } else {
            KitBrandMark(.annotator, size: size)
        }
    }
}

/// Spaces' supplied layout logo.
public struct SpacesVectorMark: View {
    public var size: CGFloat
    public init(size: CGFloat = 34) { self.size = size }
    public var body: some View { KitBrandMark(.spaces, size: size) }
}

/// The shipped app icon artwork: a square that fills the whole canvas, with no inset, rim or shadow.
/// The system applies its own icon mask (and shadow) to it, on macOS 26 and later as on iOS.
/// Export this, never a pre-masked tile: a squircle inside a transparent margin gets a second
/// translucent frame from macOS. The mark is 67.2% of the canvas, as on iOS, so glyph size is
/// the same across products and platforms.
public struct KitAppIconArtwork: View {
    public let app: KitBrandApp
    public var dark: Bool
    public var size: CGFloat

    public init(_ app: KitBrandApp, dark: Bool = false, size: CGFloat = 1024) {
        self.app = app
        self.dark = dark
        self.size = size
    }

    public static let markScale: CGFloat = 0.672

    public var body: some View {
        ZStack {
            (dark ? Color(white: 0.12) : Color.white)
            KitBrandMark(app, size: size * Self.markScale)
                .foregroundStyle(dark ? Color.white : Color.black)
        }
        .frame(width: size, height: size)
    }
}

/// Previews an app icon as the system shows it: the full-bleed artwork inside the system squircle.
/// The hairline and shadow only help the preview stand out from the page; they are not in the exported artwork.
public struct KitAppIconTile: View {
    public enum Platform: String, CaseIterable, Sendable {
        case macOS = "macOS"
        case iPhone = "iPhone"
        case iPad = "iPad"
        case dev = "Dev / Dark"
    }

    public let app: KitBrandApp
    public var platform: Platform = .macOS
    public var size: CGFloat = 64

    public init(_ app: KitBrandApp, platform: Platform = .macOS, size: CGFloat = 64) {
        self.app = app
        self.platform = platform
        self.size = size
    }

    private var inverted: Bool { platform == .dev }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.225, style: .continuous)
        KitAppIconArtwork(app, dark: inverted, size: size)
            .clipShape(shape)
            .overlay {
                shape.strokeBorder(inverted ? Color.white.opacity(0.12) : Color.black.opacity(0.08), lineWidth: 0.5)
            }
            .shadow(color: Color.black.opacity(0.12), radius: size * 0.035, y: size * 0.025)
            .accessibilityLabel("\(app.name), \(platform.rawValue) app icon")
    }
}

/// Renders an app's top menu bar status icon in normal, active, or dev states.
public struct KitMenuBarIconView: View {
    public enum Variant: String, CaseIterable, Sendable {
        case standard = "Idle"
        case active = "Active"
        case outline = "Dev"
    }

    public let app: KitBrandApp
    public var variant: Variant = .standard
    public var size: CGFloat = 18

    public init(_ app: KitBrandApp, variant: Variant = .standard, size: CGFloat = 18) {
        self.app = app
        self.variant = variant
        self.size = size
    }

    /// Every supplied status glyph uses the same 16 pt artwork in an 18 pt canvas.
    public static func artworkSize(for app: KitBrandApp, canvasSize: CGFloat) -> CGFloat {
        canvasSize * (16.0 / 18.0)
    }

    private var assetName: String {
        let state = variant == .active ? "active" : "idle"
        switch app {
        case .operator, .annotator, .treadmill: return "brand-\(app.rawValue)-menu-\(state)"
        case .vault, .spaces, .designkit: return "brand-\(app.rawValue)-menu"
        }
    }

    public var body: some View {
        Image(assetName, bundle: .module)
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: Self.artworkSize(for: app, canvasSize: size),
                   height: Self.artworkSize(for: app, canvasSize: size))
            .frame(width: size, height: size)
            .accessibilityLabel("\(app.name), \(variant.rawValue)")
    }
}

#if os(macOS)
import AppKit

/// Sized template images for AppKit status items and SwiftUI MenuBarExtra labels.
/// MenuBarExtra uses the image's native size rather than a resizable view's frame.
@MainActor
public enum KitBrandImages {
    public static func menuBarIcon(_ app: KitBrandApp, variant: KitMenuBarIconView.Variant = .standard,
                                   size: CGFloat = 18) -> NSImage? {
        let state = variant == .active ? "active" : "idle"
        let name: String
        switch app {
        case .operator, .annotator, .treadmill: name = "brand-\(app.rawValue)-menu-\(state)"
        case .vault, .spaces, .designkit: name = "brand-\(app.rawValue)-menu"
        }
        guard let artwork = Bundle.module.image(forResource: name),
              artwork.size.width > 0, artwork.size.height > 0 else { return nil }
        let extent = KitMenuBarIconView.artworkSize(for: app, canvasSize: size)
        let scale = extent / max(artwork.size.width, artwork.size.height)
        let dimensions = NSSize(width: artwork.size.width * scale, height: artwork.size.height * scale)
        let rect = NSRect(x: (size - dimensions.width) / 2, y: (size - dimensions.height) / 2,
                          width: dimensions.width, height: dimensions.height)
        let image = NSImage(size: NSSize(width: size, height: size), flipped: false) { _ in
            artwork.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1)
            return true
        }
        image.isTemplate = true
        return image
    }
}
#endif
