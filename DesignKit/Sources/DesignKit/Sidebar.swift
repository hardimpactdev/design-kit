import SwiftUI

/// A sidebar row: icon, title, optional count. Selection uses a quiet fill, neutral by default.
public struct KitSidebarRow: View {
    @Environment(\.kitTheme) private var theme
    let title: String
    private let icon: AnyView
    private let tintIcon: Bool
    let count: Int?
    let selected: Bool
    let action: () -> Void
    @State private var hovering = false

    public init(_ title: String, icon: KitIcon, count: Int? = nil, selected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.icon = AnyView(KitIconImage(icon, size: 14))
        self.tintIcon = true
        self.count = count
        self.selected = selected
        self.action = action
    }

    /// A row whose icon is already the right artwork, such as an app icon.
    /// Set `tintIcon` when the artwork is a template and should follow the row color.
    public init<Icon: View>(_ title: String, selected: Bool, tintIcon: Bool = false, @ViewBuilder icon: () -> Icon, action: @escaping () -> Void) {
        self.title = title
        self.icon = AnyView(icon())
        self.tintIcon = tintIcon
        self.count = nil
        self.selected = selected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Group {
                    if tintIcon {
                        icon.foregroundStyle(selected ? AnyShapeStyle(.primary) : AnyShapeStyle(.secondary))
                    } else {
                        icon
                    }
                }
                .frame(width: 20, height: 20)
                Text(title).font(.kitBody)
                Spacer(minLength: 4)
                if let count {
                    Text("\(count)").font(.kitDetail).foregroundStyle(.tertiary).monospacedDigit()
                }
            }
            .padding(.horizontal, 8)
            .frame(height: 31)
            .contentShape(Rectangle())
            .background(selected ? theme.selection : hovering ? Color.kitHover : .clear,
                        in: RoundedRectangle(cornerRadius: Kit.Radius.row, style: .continuous))
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
    }
}

/// A small section label in a sidebar or list.
public struct KitSectionLabel: View {
    let title: String
    public init(_ title: String) { self.title = title }
    public var body: some View {
        Text(title)
            .font(.kitSection)
            .foregroundStyle(.tertiary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 8)
            .padding(.top, 12)
            .padding(.bottom, 3)
    }
}
