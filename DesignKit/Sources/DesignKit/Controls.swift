import SwiftUI

/// A small borderless icon button that darkens on hover. `size` is the icon's point size;
/// `spinning` turns the icon while work runs (a sync, a refresh).
public struct KitIconButton: View {
    let icon: KitIcon
    let help: String
    let size: CGFloat
    let spinning: Bool
    let action: () -> Void
    @State private var hovering = false

    public init(_ icon: KitIcon, help: String, size: CGFloat = 13, spinning: Bool = false, action: @escaping () -> Void) {
        self.icon = icon
        self.help = help
        self.size = size
        self.spinning = spinning
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            KitIconImage(icon, size: size, weight: .medium, spinning: spinning)
                #if os(iOS)
                .frame(width: max(size + 11, 36), height: max(size + 9, 36))
                #else
                .frame(width: size + 11, height: size + 9)
                #endif
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(hovering ? HierarchicalShapeStyle.primary : .secondary)
        .background(hovering ? Color.kitHover : .clear, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
        .onHover { hovering = $0 }
        .help(help)
    }
}

/// A native switch. macOS owns its accent, inactive-window and disabled appearance.
public struct KitSwitch: View {
    @Binding var isOn: Bool
    let label: String

    public init(_ label: String, isOn: Binding<Bool>) {
        self.label = label
        _isOn = isOn
    }

    public var body: some View {
        Toggle(label, isOn: $isOn).toggleStyle(KitSwitchStyle()).labelsHidden()
    }
}

public struct KitSwitchStyle: ToggleStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        Toggle(isOn: configuration.$isOn) { configuration.label }
            .toggleStyle(.switch)
            .labelsHidden()
            // Clear the surrounding neutral kit tint; let the system choose its accent.
            .tint(nil)
            #if os(iOS)
            .controlSize(.regular)
            #else
            .controlSize(.small)
            #endif
            .fixedSize()
    }
}

/// Buttons and selects in rows: 28 pt, a raised surface, a hairline
/// border and a light shadow; they darken a little on hover and press in to 97 %.
/// Destructive buttons keep the same box with red text.
public struct KitButtonStyle: ButtonStyle {
    public init() {}
    public func makeBody(configuration: Configuration) -> some View {
        KitButtonBody(configuration: configuration)
    }
}

private struct KitButtonBody: View {
    let configuration: ButtonStyleConfiguration
    @State private var hovering = false
    @Environment(\.isEnabled) private var enabled

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 7, style: .continuous)
        configuration.label
            .font(.kitButton)
            .foregroundStyle(configuration.role == .destructive ? AnyShapeStyle(Color.red) : AnyShapeStyle(.primary))
            .padding(.horizontal, 12)
            .frame(height: Kit.controlHeight)
            .background {
                shape.fill(Color.kitRaised)
                shape.fill(Color.primary.opacity(configuration.isPressed ? 0.09 : hovering ? 0.04 : 0))
            }
            .overlay(shape.strokeBorder(Color.kitBorder, lineWidth: 0.5))
            .shadow(color: Color.kitRaisedShadow, radius: 1.5, y: 0.5)
            .contentShape(shape)
            .opacity(enabled ? 1 : 0.45)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(Kit.Motion.fast, value: configuration.isPressed)
            .onHover { hovering = $0 }
    }
}

public extension ButtonStyle where Self == KitButtonStyle {
    static var kit: KitButtonStyle { KitButtonStyle() }
}

/// A select in a row: the chosen option in a `KitButtonStyle` box with chevrons, opening a menu.
/// `bordered: false` drops the box, for a value among fields in an editing group.
public struct KitPicker<Value: Hashable>: View {
    @Binding var selection: Value
    let options: [(value: Value, title: String)]
    let bordered: Bool
    let glass: Bool

    public init(selection: Binding<Value>, options: [(value: Value, title: String)], bordered: Bool = true, glass: Bool = false) {
        _selection = selection
        self.options = options
        self.bordered = bordered
        self.glass = glass
    }

    public var body: some View {
        Menu {
            ForEach(options.indices, id: \.self) { index in
                let option = options[index]
                Button { selection = option.value } label: {
                    if option.value == selection { Label(option.title, systemImage: "checkmark") } else { Text(option.title) }
                }
            }
        } label: {
            HStack(spacing: bordered ? 10 : 6) {
                Text(options.first { $0.value == selection }?.title ?? "").font(bordered ? .kitButton : .kitBody)
                KitIconImage(.upDown, size: 10, weight: .semibold).foregroundStyle(.secondary)
            }
            .contentShape(Rectangle())
        }
        .menuStyle(.button)
        .modifier(KitPickerChrome(bordered: bordered, glass: glass))
        .menuIndicator(.hidden)
        .fixedSize()
    }
}

private struct KitPickerChrome: ViewModifier {
    let bordered: Bool
    let glass: Bool
    @Environment(\.kitToolbarHeight) private var toolbarHeight

    func body(content: Content) -> some View {
        if glass {
            content
                .buttonStyle(.plain)
                .padding(.horizontal, 12)
                .frame(height: toolbarHeight)
                .glassEffect(.regular.interactive(), in: Capsule())
        } else if bordered {
            content.buttonStyle(.kit)
        } else {
            content.buttonStyle(.plain)
        }
    }
}

/// The one prominent action on a screen: a small solid capsule in ink. Disabled, it fades to a
/// tile without a shadow, so it no longer reads as the way forward.
public struct KitPrimaryButtonStyle: ButtonStyle {
    public init() {}
    public func makeBody(configuration: Configuration) -> some View {
        KitPrimaryBody(configuration: configuration)
    }
}

private struct KitPrimaryBody: View {
    @Environment(\.kitTheme) private var theme
    let configuration: ButtonStyleConfiguration
    @Environment(\.isEnabled) private var enabled

    var body: some View {
        configuration.label
            .font(.kitButton)
            .foregroundStyle(enabled ? AnyShapeStyle(theme.onAccent) : AnyShapeStyle(.tertiary))
            .padding(.horizontal, 16)
            .frame(height: Kit.prominentHeight)
            .background(enabled ? theme.accent : Color.kitTile, in: Capsule())
            .shadow(color: .black.opacity(enabled ? 0.15 : 0), radius: 4, y: 2)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(Kit.Motion.fast, value: configuration.isPressed)
            .animation(Kit.Motion.fast, value: enabled)
    }
}

public extension ButtonStyle where Self == KitPrimaryButtonStyle {
    static var kitPrimary: KitPrimaryButtonStyle { KitPrimaryButtonStyle() }
}

/// A text field for forms such as sign-in: 30 pt, the field surface, a hairline border and a
/// focus ring. `secure` hides the text.
public struct KitTextField: View {
    let prompt: String
    @Binding var text: String
    let secure: Bool
    @FocusState private var focused: Bool

    public init(_ prompt: String, text: Binding<String>, secure: Bool = false) {
        self.prompt = prompt
        _text = text
        self.secure = secure
    }

    public var body: some View {
        Group {
            if secure { SecureField(prompt, text: $text) } else { TextField(prompt, text: $text) }
        }
        .textFieldStyle(.plain)
        .font(.kitBody)
        .focused($focused)
        .padding(.horizontal, 10)
        .frame(height: Kit.prominentHeight)
        .background(Color.kitRaised, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .strokeBorder(focused ? Color.primary.opacity(0.35) : Color.kitBorder, lineWidth: focused ? 1 : 0.5)
        }
    }
}

/// Search on the content side. ⌘F focuses it. With `onClose`, it opens focused and has a close
/// button; Escape or closing clears it and calls `onClose`, so it can stand in for a search icon.
public struct KitSearchField: View {
    @Binding var text: String
    let prompt: String
    let onClose: (() -> Void)?
    @FocusState private var focused: Bool

    public init(text: Binding<String>, prompt: String = "Search", onClose: (() -> Void)? = nil) {
        _text = text
        self.prompt = prompt
        self.onClose = onClose
    }

    private func close() {
        text = ""
        focused = false
        onClose?()
    }

    /// With `onClose`, the field is search mode in a top bar: the whole bar is the input, with no
    /// box around it. The magnifier starts where the bar's title starts.
    private var inBar: Bool { onClose != nil }

    public var body: some View {
        HStack(spacing: inBar ? 8 : 5) {
            KitIconImage(.search, size: inBar ? 14 : 12).foregroundStyle(inBar ? .secondary : .tertiary)
            TextField(prompt, text: $text).textFieldStyle(.plain).font(inBar ? .kitBody : .kitLabel).focused($focused)
            if onClose != nil {
                Button(action: close) { KitIconImage(.close, size: 13) }
                    .buttonStyle(.plain).foregroundStyle(.tertiary).help("Close search")
            } else if text.isEmpty {
                Text("⌘F").font(.system(size: 11.5)).foregroundStyle(.tertiary)
            } else {
                Button { text = "" } label: { KitIconImage(.clear, size: 12) }
                    .buttonStyle(.plain).foregroundStyle(.tertiary)
            }
        }
        .padding(.horizontal, inBar ? 0 : 8)
        .frame(height: 30)
        .background {
            if !inBar { RoundedRectangle(cornerRadius: Kit.Radius.row, style: .continuous).fill(Color.kitHover) }
        }
        .overlay {
            if !inBar {
                RoundedRectangle(cornerRadius: Kit.Radius.row, style: .continuous)
                    .strokeBorder(focused ? Color.primary.opacity(0.22) : Color.kitSeparator, lineWidth: focused ? 1 : 0.5)
            }
        }
        .onAppear { if onClose != nil { focused = true } }
        #if os(macOS)
        .background {
            Button("Search") { focused = true }.keyboardShortcut("f").opacity(0).frame(width: 0, height: 0)
        }
        .onExitCommand { if onClose != nil { close() } else { text = ""; focused = false } }
        #endif
    }
}

/// A choice between a few views or modes: segments of one width on a
/// tile, and one raised indicator that slides to the chosen segment with ease-out. As tall as a
/// `.kit` button, so it sits in the same rows.
public struct KitSegmented<Value: Hashable>: View {
    @Binding var selection: Value
    let options: [(value: Value, title: String)]
    let glass: Bool
    @State private var hovered: Int?
    @Environment(\.kitToolbarHeight) private var toolbarHeight

    public init(selection: Binding<Value>, options: [(value: Value, title: String)], glass: Bool = false) {
        _selection = selection
        self.options = options
        self.glass = glass
    }

    private var index: Int { options.firstIndex { $0.value == selection } ?? 0 }
    private var segmentHeight: CGFloat { (glass ? toolbarHeight : Kit.controlHeight) - 4 }

    public var body: some View {
        let control = KitEqualWidths(spacing: 2) {
            ForEach(options.indices, id: \.self) { index in
                let option = options[index]
                let chosen = index == self.index
                Button { selection = option.value } label: {
                    Text(option.title)
                        .font(.kitButton)
                        .lineLimit(1)
                        .padding(.horizontal, 10)
                        .frame(maxWidth: .infinity)
                        .frame(height: segmentHeight)
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .foregroundStyle(chosen || hovered == index ? HierarchicalShapeStyle.primary : .secondary)
                .onHover { hovered = $0 ? index : (hovered == index ? nil : hovered) }
                .accessibilityAddTraits(chosen ? .isSelected : [])
            }
        }
        // The indicator is one shape that moves, so it slides instead of fading between segments.
        .background { indicator }
        .padding(2)
        .animation(Kit.Motion.base, value: index)
        .accessibilityElement(children: .contain)

        if glass {
            control.glassEffect(.regular.interactive(), in: Capsule())
        } else {
            control.background(Color.kitTile, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
        }
    }

    private var indicator: some View {
        GeometryReader { geometry in
            let count = CGFloat(max(options.count, 1))
            let width = (geometry.size.width - 2 * (count - 1)) / count
            Group {
                if glass {
                    Capsule()
                        .fill(Color.primary.opacity(0.14))
                } else {
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(Color.kitRaised)
                        // In dark mode the raised surface is darker than the tile under it; lift it above.
                        .overlay(RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(Color.kitDynamic(light: 0xFFFFFF, lightAlpha: 0, dark: 0xFFFFFF, darkAlpha: 0.08)))
                        .overlay(RoundedRectangle(cornerRadius: 5, style: .continuous).strokeBorder(Color.kitSeparator, lineWidth: 0.5))
                        .shadow(color: Color.kitRaisedShadow, radius: 1, y: 0.5)
                }
            }
            .frame(width: width)
            .offset(x: CGFloat(index) * (width + 2))
        }
    }
}

/// Lays out views in a row, each as wide as the widest, as segments are.
struct KitEqualWidths: Layout {
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let gaps = spacing * CGFloat(max(subviews.count - 1, 0))
        return CGSize(width: (sizes.map(\.width).max() ?? 0) * CGFloat(subviews.count) + gaps,
                      height: sizes.map(\.height).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let count = CGFloat(max(subviews.count, 1))
        let width = (bounds.width - spacing * (count - 1)) / count
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + CGFloat(index) * (width + spacing), y: bounds.midY), anchor: .leading,
                          proposal: ProposedViewSize(width: width, height: bounds.height))
        }
    }
}
