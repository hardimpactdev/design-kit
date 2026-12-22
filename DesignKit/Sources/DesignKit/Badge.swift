import SwiftUI

/// A compact status indicator: a coloured dot (or turning arc while working) next to a short
/// label, such as Connected, Reconnecting, or Failed. Calls `.fixedSize()` so it never collapses
/// into a circle inside iOS 26/27 Liquid Glass toolbars.
public struct KitStatusPill: View {
    public enum Tone: Sendable, Hashable {
        case neutral, ok, working, warning, error
    }

    public enum Chrome: Sendable, Hashable {
        /// No background capsule; fits inside Liquid Glass toolbar items or inline headers.
        case plain
        /// A subtle `kitTile` capsule with a hairline border for standalone placement.
        case capsule
    }

    let title: String
    let tone: Tone
    let chrome: Chrome

    public init(_ title: String, tone: Tone = .neutral, chrome: Chrome = .plain) {
        self.title = title
        self.tone = tone
        self.chrome = chrome
    }

    public var body: some View {
        HStack(spacing: Kit.Space.s) {
            indicator
            Text(title)
                .font(.kitDetail)
                .foregroundStyle(labelStyle)
        }
        .lineLimit(1)
        .padding(.horizontal, chrome == .capsule ? Kit.Space.m : Kit.Space.s)
        .padding(.vertical, chrome == .capsule ? Kit.Space.xs : 0)
        .background {
            if chrome == .capsule {
                Capsule().fill(Color.kitTile)
            }
        }
        .overlay {
            if chrome == .capsule {
                Capsule().strokeBorder(Color.kitSeparator, lineWidth: 0.5)
            }
        }
        .fixedSize()
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var indicator: some View {
        switch tone {
        case .neutral:
            Circle()
                .fill(Color.secondary.opacity(0.45))
                .frame(width: 7, height: 7)
        case .ok:
            Circle()
                .fill(Color.kitSuccessIcon)
                .frame(width: 7, height: 7)
        case .working:
            KitStatusIcon(.working, size: 12, label: title)
        case .warning:
            Circle()
                .fill(Color.kitWarningIcon)
                .frame(width: 7, height: 7)
        case .error:
            Circle()
                .fill(Color.kitErrorText)
                .frame(width: 7, height: 7)
        }
    }

    private var labelStyle: AnyShapeStyle {
        switch tone {
        case .error: AnyShapeStyle(Color.kitErrorText)
        default: AnyShapeStyle(.secondary)
        }
    }
}

/// A compact chip or badge for git branches, counts and short metadata. Uses `.fixedSize()` by
/// default so it never collapses inside iOS 26/27 Liquid Glass toolbars; pass `truncates: true`
/// when placing long values inside a narrow row.
public struct KitBadge: View {
    public enum Tone: Sendable, Hashable {
        case neutral, prominent, warning, error
    }

    let text: String
    let icon: KitIcon?
    let monospaced: Bool
    let tone: Tone
    let truncates: Bool

    public init(
        _ text: String,
        icon: KitIcon? = nil,
        monospaced: Bool = false,
        tone: Tone = .neutral,
        truncates: Bool = false
    ) {
        self.text = text
        self.icon = icon
        self.monospaced = monospaced
        self.tone = tone
        self.truncates = truncates
    }

    public init(count: Int, tone: Tone = .neutral) {
        self.init("\(count)", icon: nil, monospaced: true, tone: tone, truncates: false)
    }

    public var body: some View {
        HStack(spacing: Kit.Space.xs) {
            if let icon {
                KitIconImage(icon, size: 11)
                    .foregroundStyle(iconStyle)
            }
            Text(text)
                .font(monospaced ? .kitDetail.monospaced() : .kitDetail)
                .foregroundStyle(textStyle)
                .lineLimit(1)
                .truncationMode(monospaced ? .middle : .tail)
        }
        .padding(.horizontal, Kit.Space.s + 1)
        .padding(.vertical, Kit.Space.xxs + 1)
        .background(fillColor, in: Capsule())
        .fixedSize(horizontal: !truncates, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private var fillColor: Color {
        switch tone {
        case .prominent: .kitInk
        case .neutral, .warning, .error: .kitTile
        }
    }

    private var textStyle: AnyShapeStyle {
        switch tone {
        case .prominent: AnyShapeStyle(Color.kitOnInk)
        case .error: AnyShapeStyle(Color.kitErrorText)
        case .warning: AnyShapeStyle(.primary)
        case .neutral: AnyShapeStyle(.secondary)
        }
    }

    private var iconStyle: AnyShapeStyle {
        switch tone {
        case .prominent: AnyShapeStyle(Color.kitOnInk)
        case .warning: AnyShapeStyle(Color.kitWarningIcon)
        case .error: AnyShapeStyle(Color.kitErrorText)
        case .neutral: AnyShapeStyle(.secondary)
        }
    }
}
