import SwiftUI

/// Standard leading indicators for `KitListRow`.
public enum KitListRowIndicator: Sendable, Hashable {
    case idle
    case status(KitStatusIcon.Status)
    case icon(KitIcon)
}

/// An inbox or feed list row with a leading status indicator, a title, a secondary metadata line
/// (optional monospaced chip, subtitle and relative time), and a trailing accessory or chevron.
/// Uses no internal button wrapper so it works cleanly inside `List` with `.swipeActions` as well
/// as inside `KitGroup` and `NavigationLink`.
public struct KitListRow<Leading: View, Trailing: View>: View {
    let title: String
    let subtitle: String?
    let chip: String?
    let chipIcon: KitIcon?
    let timestampText: String?
    let showsChevron: Bool
    let leading: Leading
    let trailing: Trailing

    public init(
        _ title: String,
        subtitle: String? = nil,
        chip: String? = nil,
        chipIcon: KitIcon? = nil,
        timestamp: Date? = nil,
        showsChevron: Bool = true,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = title
        self.subtitle = subtitle
        self.chip = chip
        self.chipIcon = chipIcon
        self.timestampText = timestamp.map { Kit.ago($0) }
        self.showsChevron = showsChevron
        self.leading = leading()
        self.trailing = trailing()
    }

    public init(
        _ title: String,
        subtitle: String? = nil,
        chip: String? = nil,
        chipIcon: KitIcon? = nil,
        timestampText: String?,
        showsChevron: Bool = true,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = title
        self.subtitle = subtitle
        self.chip = chip
        self.chipIcon = chipIcon
        self.timestampText = timestampText
        self.showsChevron = showsChevron
        self.leading = leading()
        self.trailing = trailing()
    }

    private var hasSecondaryLine: Bool {
        (chip != nil && !(chip?.isEmpty ?? true))
            || (subtitle != nil && !(subtitle?.isEmpty ?? true))
            || (timestampText != nil && !(timestampText?.isEmpty ?? true))
    }

    public var body: some View {
        HStack(spacing: Kit.Space.l) {
            leading

            VStack(alignment: .leading, spacing: Kit.Space.xs) {
                Text(title)
                    .font(.kitBody)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                if hasSecondaryLine {
                    HStack(spacing: Kit.Space.m) {
                        if let chip, !chip.isEmpty {
                            KitBadge(chip, icon: chipIcon, monospaced: true, truncates: true)
                        }
                        if let subtitle, !subtitle.isEmpty {
                            Text(subtitle)
                                .font(.kitDetail)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        if let timestampText, !timestampText.isEmpty {
                            Text(timestampText)
                                .font(.kitDetail)
                                .foregroundStyle(.tertiary)
                                .lineLimit(1)
                                .fixedSize()
                        }
                    }
                }
            }

            Spacer(minLength: Kit.Space.s)

            trailing

            if showsChevron {
                KitIconImage(.chevronRight, size: 12)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.horizontal, Kit.rowInset)
        .padding(.vertical, Kit.Space.l)
        .frame(minHeight: Kit.rowHeight)
        .contentShape(Rectangle())
    }
}

public extension KitListRow where Leading == KitListRowIndicatorView, Trailing == KitListRowMeta {
    /// Inbox row with a standard leading indicator and optional trailing meta text.
    init(
        _ title: String,
        indicator: KitListRowIndicator? = nil,
        subtitle: String? = nil,
        chip: String? = nil,
        chipIcon: KitIcon? = nil,
        timestamp: Date? = nil,
        meta: String? = nil,
        showsChevron: Bool = true
    ) {
        self.init(
            title,
            subtitle: subtitle,
            chip: chip,
            chipIcon: chipIcon,
            timestamp: timestamp,
            showsChevron: showsChevron,
            leading: { KitListRowIndicatorView(indicator: indicator) },
            trailing: { KitListRowMeta(text: meta) }
        )
    }

    init(
        _ title: String,
        indicator: KitListRowIndicator? = nil,
        subtitle: String? = nil,
        chip: String? = nil,
        chipIcon: KitIcon? = nil,
        timestampText: String?,
        meta: String? = nil,
        showsChevron: Bool = true
    ) {
        self.init(
            title,
            subtitle: subtitle,
            chip: chip,
            chipIcon: chipIcon,
            timestampText: timestampText,
            showsChevron: showsChevron,
            leading: { KitListRowIndicatorView(indicator: indicator) },
            trailing: { KitListRowMeta(text: meta) }
        )
    }
}

public extension KitListRow where Leading == KitListRowIndicatorView {
    init(
        _ title: String,
        indicator: KitListRowIndicator? = nil,
        subtitle: String? = nil,
        chip: String? = nil,
        chipIcon: KitIcon? = nil,
        timestamp: Date? = nil,
        showsChevron: Bool = true,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(
            title,
            subtitle: subtitle,
            chip: chip,
            chipIcon: chipIcon,
            timestamp: timestamp,
            showsChevron: showsChevron,
            leading: { KitListRowIndicatorView(indicator: indicator) },
            trailing: trailing
        )
    }
}

public struct KitListRowIndicatorView: View {
    let indicator: KitListRowIndicator?

    public var body: some View {
        if let indicator {
            Group {
                switch indicator {
                case .idle:
                    Circle()
                        .fill(Color.secondary.opacity(0.35))
                        .frame(width: 8, height: 8)
                        .accessibilityLabel("Idle")
                case .status(let status):
                    KitStatusIcon(status, size: 16)
                case .icon(let icon):
                    KitIconImage(icon, size: 14)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 20, height: 20)
        }
    }
}

public struct KitListRowMeta: View {
    let text: String?

    public var body: some View {
        if let text, !text.isEmpty {
            Text(text)
                .font(.kitDetail)
                .foregroundStyle(.tertiary)
                .lineLimit(1)
                .fixedSize()
        }
    }
}
