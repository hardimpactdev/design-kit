import SwiftUI

/// A compact card that expands to reveal detail content, such as a thought block, tool run or
/// approval request in a chat timeline. Pass `isExpanded` to control it from the parent, or omit
/// it for local toggle state.
public struct KitCollapsibleCard<Leading: View, Trailing: View, Content: View>: View {
    let title: String
    let isExpanded: Binding<Bool>?
    let expandable: Bool
    let leading: Leading
    let trailing: Trailing
    let content: Content

    @State private var localExpanded = false
    @State private var hovering = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        _ title: String,
        isExpanded: Binding<Bool>? = nil,
        expandable: Bool = true,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.isExpanded = isExpanded
        self.expandable = expandable
        self.leading = leading()
        self.trailing = trailing()
        self.content = content()
    }

    private var expanded: Bool {
        expandable && (isExpanded?.wrappedValue ?? localExpanded)
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Kit.Radius.group, style: .continuous)

        VStack(alignment: .leading, spacing: 0) {
            if expandable {
                Button {
                    if let isExpanded {
                        isExpanded.wrappedValue.toggle()
                    } else {
                        localExpanded.toggle()
                    }
                } label: {
                    header
                        .background(hovering ? Color.kitHover : .clear)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .onHover { hovering = $0 }
                .accessibilityValue(expanded ? "Expanded" : "Collapsed")
            } else {
                header
            }

            if expanded {
                Rectangle()
                    .fill(Color.kitSeparator)
                    .frame(height: 0.5)
                    .padding(.horizontal, Kit.Space.l)

                VStack(alignment: .leading, spacing: Kit.Space.s) {
                    content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Kit.Space.l)
                .padding(.vertical, Kit.Space.m)
                .transition(.asymmetric(
                    insertion: reduceMotion ? .opacity : .opacity.combined(with: .offset(y: -4)),
                    removal: .identity
                ))
            }
        }
        .background(Color.kitSurface, in: shape)
        .clipShape(shape)
        .overlay {
            shape.strokeBorder(Color.kitSeparator, lineWidth: 0.5)
        }
        .animation(Kit.Motion.base, value: expanded)
    }

    private var header: some View {
        HStack(spacing: Kit.Space.m) {
            leading
            Text(title)
                .font(.kitDetail.weight(.medium))
                .foregroundStyle(.primary)
                .lineLimit(expanded ? nil : 1)
                .multilineTextAlignment(.leading)
            Spacer(minLength: Kit.Space.s)
            trailing
            if expandable {
                KitIconImage(.chevronRight, size: 10, weight: .semibold)
                    .foregroundStyle(.tertiary)
                    .rotationEffect(.degrees(expanded ? 90 : 0))
            }
        }
        .padding(.horizontal, Kit.Space.l)
        .padding(.vertical, Kit.Space.m)
    }
}

public extension KitCollapsibleCard where Leading == KitCollapsibleIcon, Trailing == KitCollapsibleTrailingText {
    /// A collapsible card with a `KitIcon` leading mark and optional trailing status text.
    init(
        _ title: String,
        icon: KitIcon,
        trailingText: String? = nil,
        isExpanded: Binding<Bool>? = nil,
        expandable: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.init(
            title,
            isExpanded: isExpanded,
            expandable: expandable,
            leading: { KitCollapsibleIcon(icon: icon) },
            trailing: { KitCollapsibleTrailingText(text: trailingText) },
            content: content
        )
    }
}

public extension KitCollapsibleCard where Leading == KitStatusIcon, Trailing == KitCollapsibleTrailingText {
    /// A collapsible card with a `KitStatusIcon` leading mark and optional trailing status text.
    init(
        _ title: String,
        status: KitStatusIcon.Status,
        statusLabel: String? = nil,
        trailingText: String? = nil,
        isExpanded: Binding<Bool>? = nil,
        expandable: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.init(
            title,
            isExpanded: isExpanded,
            expandable: expandable,
            leading: { KitStatusIcon(status, size: 14, label: statusLabel) },
            trailing: { KitCollapsibleTrailingText(text: trailingText) },
            content: content
        )
    }
}

public extension KitCollapsibleCard where Trailing == EmptyView {
    init(
        _ title: String,
        isExpanded: Binding<Bool>? = nil,
        expandable: Bool = true,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder content: () -> Content
    ) {
        self.init(
            title,
            isExpanded: isExpanded,
            expandable: expandable,
            leading: leading,
            trailing: { EmptyView() },
            content: content
        )
    }
}

public struct KitCollapsibleIcon: View {
    let icon: KitIcon
    public var body: some View {
        KitIconImage(icon, size: 13)
            .foregroundStyle(.secondary)
    }
}

public struct KitCollapsibleTrailingText: View {
    let text: String?
    public var body: some View {
        if let text, !text.isEmpty {
            Text(text)
                .font(.kitDetail)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }
}
