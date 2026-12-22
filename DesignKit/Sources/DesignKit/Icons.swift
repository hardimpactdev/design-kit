import SwiftUI
#if DEBUG
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif
#endif

/// Every icon the kit and its apps use, by one name, drawn from the icon set in the environment.
/// App icons use SuperHeroicons (20 pt solid); SF Symbols support native system controls.
public enum KitIcon: String, CaseIterable, Sendable {
    case allItems, favorite, key, clock, terminal, database, note, card, settings, lock, sync
    case copy, check, eye, eyeSlash, plus, more, search, upDown, clear, touchID, arrowRight
    case trash, health, identity, folder, pending, warning, done, alert, attachment, openLink, restore, chevronRight
    case file, remove, generate, edit, compare, scan
    // Sections, settings and the recorder.
    case microphone, dictionary, bolt, bookmark, trigger, transcript, setup, server, globe, info
    case download, upload, speaker, power, desktop, close, play
    // Playback controls.
    case pause, stop
    // Chat composer and git metadata.
    case arrowUp, branch

    /// The SF Symbol, in its solid variant where one exists.
    public var symbol: String {
        switch self {
        case .allItems: "square.grid.2x2.fill"
        case .favorite: "star.fill"
        case .key: "key.fill"
        case .clock: "clock.fill"
        case .terminal: "terminal.fill"
        case .database: "cylinder.fill"
        case .note: "doc.text.fill"
        case .card: "creditcard.fill"
        case .settings: "gearshape.fill"
        case .lock: "lock.fill"
        case .sync: "arrow.triangle.2.circlepath"
        case .copy: "doc.on.doc.fill"
        case .check: "checkmark"
        case .eye: "eye.fill"
        case .eyeSlash: "eye.slash.fill"
        case .plus: "plus"
        case .more: "ellipsis"
        case .search: "magnifyingglass"
        case .upDown: "chevron.up.chevron.down"
        case .clear: "xmark.circle.fill"
        case .touchID: "touchid"
        case .arrowRight: "arrow.right"
        case .trash: "trash.fill"
        case .health: "heart.text.clipboard.fill"
        case .identity: "person.text.rectangle.fill"
        case .folder: "folder.fill"
        case .pending: "clock.arrow.circlepath"
        case .warning: "exclamationmark.triangle.fill"
        case .done: "checkmark.circle.fill"
        case .alert: "exclamationmark.circle.fill"
        case .attachment: "paperclip"
        case .openLink: "arrow.up.right.square.fill"
        case .restore: "arrow.uturn.backward"
        case .chevronRight: "chevron.right"
        case .file: "doc.fill"
        case .remove: "minus.circle.fill"
        case .generate: "dice.fill"
        case .edit: "pencil"
        case .compare: "arrow.left.arrow.right"
        case .scan: "qrcode.viewfinder"
        case .microphone: "mic.fill"
        case .dictionary: "book.fill"
        case .bolt: "bolt.fill"
        case .bookmark: "bookmark.fill"
        case .trigger: "cursorarrow.rays"
        case .transcript: "text.bubble.fill"
        case .setup: "sparkles"
        case .server: "server.rack"
        case .globe: "globe"
        case .info: "info.circle.fill"
        case .download: "tray.and.arrow.down.fill"
        case .upload: "tray.and.arrow.up.fill"
        case .speaker: "speaker.wave.2.fill"
        case .power: "power"
        case .desktop: "desktopcomputer"
        case .close: "xmark"
        case .play: "play.fill"
        case .pause: "pause.fill"
        case .stop: "stop.fill"
        case .arrowUp: "arrow.up"
        case .branch: "arrow.triangle.branch"
        }
    }

    /// The Heroicons mini (20 pt) solid icon, in the package's asset catalog as `hero-<name>`.
    var heroicon: String {
        switch self {
        case .allItems: "squares-2x2"
        case .favorite: "star"
        case .key: "key"
        case .clock: "clock"
        case .terminal: "command-line"
        case .database: "circle-stack"
        case .note: "document-text"
        case .card: "credit-card"
        case .settings: "cog-6-tooth"
        case .lock: "lock-closed"
        case .sync: "arrow-path"
        case .copy: "document-duplicate"
        case .check: "check"
        case .eye: "eye"
        case .eyeSlash: "eye-slash"
        case .plus: "plus"
        case .more: "ellipsis-horizontal"
        case .search: "magnifying-glass"
        case .upDown: "chevron-up-down"
        case .clear: "x-circle"
        case .touchID: "finger-print"
        case .arrowRight: "arrow-right"
        case .trash: "trash"
        case .health: "heart"
        case .identity: "identification"
        case .folder: "folder"
        case .pending: "cloud-arrow-up"
        case .warning: "exclamation-triangle"
        case .done: "check-circle"
        case .alert: "exclamation-circle"
        case .attachment: "paper-clip"
        case .openLink: "arrow-top-right-on-square"
        case .restore: "arrow-uturn-left"
        case .chevronRight: "chevron-right"
        case .file: "document"
        case .remove: "minus-circle"
        case .generate: "sparkles"
        case .edit: "pencil"
        case .compare: "arrows-right-left"
        case .scan: "qr-code"
        case .microphone: "microphone"
        case .dictionary: "book-open"
        case .bolt: "bolt"
        case .bookmark: "bookmark"
        case .trigger: "cursor-arrow-rays"
        case .transcript: "chat-bubble-bottom-center-text"
        case .setup: "sparkles"
        case .server: "server"
        case .globe: "globe-alt"
        case .info: "information-circle"
        case .download: "arrow-down-tray"
        case .upload: "arrow-up-tray"
        case .speaker: "speaker-wave"
        case .power: "power"
        case .desktop: "computer-desktop"
        case .close: "x-mark"
        case .play: "play"
        case .pause: "pause"
        case .stop: "stop"
        case .arrowUp: "arrow-up"
        case .branch: "git-branch"
        }
    }

    /// How much larger than the point size Heroicons draws to match an SF glyph: the mini set keeps
    /// about two points of its 20 pt grid free on each side.
    var heroScale: CGFloat {
        switch self {
        case .more, .check, .plus, .chevronRight, .upDown, .close: 1.3
        default: 1.2
        }
    }
}

/// Heroicons for app icons; SF Symbols for native system controls.
public enum KitIconSet: String, CaseIterable, Identifiable, Sendable {
    case sfSymbols = "SF Symbols"
    case heroicons = "Heroicons"
    public var id: String { rawValue }
}

public extension EnvironmentValues {
    @Entry var kitIconSet: KitIconSet = .heroicons
}

/// A `KitIcon` or any SuperHeroicons library icon at a point size, in the current foreground style.
/// `spinning` turns it while work runs.
public struct KitIconImage: View {
    private enum Source {
        case icon(KitIcon, weight: Font.Weight)
        case library(String, scale: CGFloat)
    }

    private let source: Source
    let size: CGFloat
    let spinning: Bool
    @Environment(\.kitIconSet) private var set

    public init(_ icon: KitIcon, size: CGFloat, weight: Font.Weight = .regular, spinning: Bool = false) {
        self.source = .icon(icon, weight: weight)
        self.size = size
        self.spinning = spinning
    }

    /// Draws any icon from the SuperHeroicons catalog by its library name (without the `hero-` prefix).
    /// Validated against the bundled asset catalog in `DEBUG` builds.
    public init(named name: String, size: CGFloat, scale: CGFloat = 1.2, spinning: Bool = false) {
        #if DEBUG
        Self.assertCatalogContains(name)
        #endif
        self.source = .library(name, scale: scale)
        self.size = size
        self.spinning = spinning
    }

    public var body: some View {
        switch source {
        case .icon(let icon, let weight):
            switch set {
            case .sfSymbols:
                Image(systemName: icon.symbol)
                    .font(.system(size: size, weight: weight))
                    .contentTransition(.symbolEffect(.replace))
                    .symbolEffect(.rotate, options: .repeat(.continuous), isActive: spinning)
            case .heroicons:
                heroImage(named: icon.heroicon, scale: icon.heroScale)
            }
        case .library(let name, let scale):
            heroImage(named: name, scale: scale)
        }
    }

    private func heroImage(named name: String, scale: CGFloat) -> some View {
        Image("hero-" + name, bundle: .module)
            .renderingMode(.template)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: size * scale, height: size * scale)
            .modifier(KitSpin(active: spinning))
    }

    #if DEBUG
    private static func assertCatalogContains(_ name: String) {
        let assetName = "hero-" + name
        #if canImport(UIKit)
        let exists = UIImage(named: assetName, in: .module, with: nil) != nil
        #elseif canImport(AppKit)
        let exists = Bundle.module.image(forResource: assetName) != nil
        #else
        let exists = true
        #endif
        assert(exists, "KitIconImage(named:): '\(name)' (\(assetName)) not found in SuperHeroicons.xcassets")
    }
    #endif
}

private struct KitSpin: ViewModifier {
    let active: Bool
    @State private var angle = 0.0

    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(angle))
            .onChange(of: active, initial: true) { _, active in
                if active {
                    withAnimation(.linear(duration: 1).repeatForever(autoreverses: false)) { angle = 360 }
                } else {
                    withAnimation(Kit.Motion.fast) { angle = 0 }
                }
            }
    }
}
