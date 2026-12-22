import SwiftUI

/// Actions at the top of a column: one glass capsule per group, items split by short hairlines.
/// Put the primary action first and a `KitToolbarMenu` last.
public struct KitToolbarGroup<Content: View>: View {
    let content: Content
    let showsSeparators: Bool

    public init(showsSeparators: Bool = true, @ViewBuilder content: () -> Content) {
        self.showsSeparators = showsSeparators
        self.content = content()
    }

    public var body: some View {
        Group(subviews: content) { subviews in
            HStack(spacing: 0) {
                ForEach(subviews) { subview in
                    if showsSeparators && subview.id != subviews.first?.id {
                        Rectangle().fill(Color.kitSeparator).frame(width: 0.5, height: 14)
                    }
                    subview
                }
            }
        }
        .padding(2)
        .glassEffect(.regular.interactive(), in: Capsule())
    }
}

/// A button inside a `KitToolbarGroup`: an icon or a short word.
public struct KitToolbarButton: View {
    let label: KitToolbarLabel.Content
    let help: String
    let action: () -> Void
    @State private var hovering = false

    public init(icon: KitIcon, help: String, action: @escaping () -> Void) {
        label = .icon(icon)
        self.help = help
        self.action = action
    }

    public init(_ title: String, help: String? = nil, action: @escaping () -> Void) {
        label = .text(title)
        self.help = help ?? title
        self.action = action
    }

    public var body: some View {
        Button(action: action) { KitToolbarLabel(content: label, hovering: hovering) }
            .buttonStyle(.plain)
            .onHover { hovering = $0 }
            .help(help)
    }
}

/// A pull-down menu inside a `KitToolbarGroup`, drawn like its buttons.
public struct KitToolbarMenu<Items: View>: View {
    let icon: KitIcon
    let help: String
    let items: Items
    @State private var hovering = false

    public init(icon: KitIcon = .more, help: String = "More", @ViewBuilder items: () -> Items) {
        self.icon = icon
        self.help = help
        self.items = items()
    }

    public var body: some View {
        Menu { items } label: { KitToolbarLabel(content: .icon(icon), hovering: hovering) }
            .menuStyle(.button)
            .buttonStyle(.plain)
            .menuIndicator(.hidden)
            .fixedSize()
            .onHover { hovering = $0 }
            .help(help)
    }
}

public struct KitToolbarLabel: View {
    public enum Content { case icon(KitIcon), text(String) }
    let content: Content
    let hovering: Bool

    @Environment(\.kitToolbarHeight) private var height

    public var body: some View {
        Group {
            switch content {
            case .icon(let icon):
                // Square, so a lone icon makes a round group and its hover is a circle.
                KitIconImage(icon, size: height * 0.43, weight: .medium).frame(width: height - 4)
            case .text(let title):
                Text(title).font(.kitButton).padding(.horizontal, 11)
            }
        }
        .frame(height: height - 4)
        .foregroundStyle(.primary)
        .background(hovering ? Color.kitHover : .clear, in: Capsule())
        .contentShape(Capsule())
    }
}

public extension EnvironmentValues {
    /// The height of `KitToolbarGroup`s here. The iPhone's floating bars set one taller height so
    /// every glass control in them matches.
    @Entry var kitToolbarHeight: CGFloat = Kit.toolbarGroupHeight
}
