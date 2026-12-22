import SwiftUI

/// A sheet for editing or reviewing: the title at the top left, groups on the content colour, and
/// the actions at the bottom right, Cancel before the primary action as macOS orders them. `status`
/// shows work in progress at the bottom left. `borderedHeader` replaces the top scroll fade with
/// the footer's exact hairline for entry editors. The sheet itself stays the system's.
public struct KitSheet<Content: View, Actions: View>: View {
    let title: String
    let status: String?
    let borderedHeader: Bool
    let content: Content
    let actions: Actions
    private let barHeight: CGFloat = 58

    public init(_ title: String, status: String? = nil, borderedHeader: Bool = false, @ViewBuilder content: () -> Content,
                @ViewBuilder actions: () -> Actions) {
        self.title = title
        self.status = status
        self.borderedHeader = borderedHeader
        self.content = content()
        self.actions = actions()
    }

    public var body: some View {
        scrollContent
            .safeAreaInset(edge: .top, spacing: 0) {
                HStack {
                    Text(title).font(.kitTitle)
                    Spacer()
                }
                .padding(.horizontal, Kit.contentInset)
                .frame(height: barHeight)
                .background { KitHeaderSurface() }
                .overlay(alignment: .bottom) {
                    if borderedHeader { separator }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                HStack(spacing: 8) {
                    if let status {
                        ProgressView().controlSize(.small)
                        Text(status).font(.kitDetail).foregroundStyle(.secondary)
                    }
                    Spacer()
                    actions
                }
                .padding(.horizontal, Kit.contentInset)
                .frame(height: barHeight)
                .background { KitHeaderSurface() }
                .overlay(alignment: .top) { separator }
            }
            .background(Color.kitContent)
    }

    @ViewBuilder private var scrollContent: some View {
        if borderedHeader {
            form.scrollEdgeEffectHidden(true, for: .top)
        } else {
            form.kitScrollFade()
        }
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Kit.contentInset)
                .padding(.vertical, Kit.contentInset)
        }
    }

    // One definition keeps the editor header and footer identical: 0.5 pt, full width, same color.
    private var separator: some View {
        Rectangle().fill(Color.kitSeparator).frame(height: 0.5)
            // Resolve the translucent stroke on the same surface at both edges.
            .background(Color.kitContent)
    }
}

/// The quiet partner of `KitPrimaryButtonStyle`: the same capsule on the raised surface, with a
/// hairline border. Cancel and Done in sheets.
public struct KitSecondaryButtonStyle: ButtonStyle {
    public init() {}
    public func makeBody(configuration: Configuration) -> some View {
        KitSecondaryBody(configuration: configuration)
    }
}

private struct KitSecondaryBody: View {
    let configuration: ButtonStyleConfiguration
    @State private var hovering = false
    @Environment(\.isEnabled) private var enabled

    var body: some View {
        configuration.label
            .font(.kitButton)
            .foregroundStyle(.primary)
            .padding(.horizontal, 16)
            .frame(height: Kit.prominentHeight)
            .background {
                Capsule().fill(Color.kitRaised)
                Capsule().fill(Color.primary.opacity(configuration.isPressed ? 0.09 : hovering ? 0.04 : 0))
            }
            .overlay(Capsule().strokeBorder(Color.kitBorder, lineWidth: 0.5))
            .shadow(color: Color.kitRaisedShadow, radius: 1.5, y: 0.5)
            .contentShape(Capsule())
            .opacity(enabled ? 1 : 0.45)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(Kit.Motion.fast, value: configuration.isPressed)
            .onHover { hovering = $0 }
    }
}

public extension ButtonStyle where Self == KitSecondaryButtonStyle {
    static var kitSecondary: KitSecondaryButtonStyle { KitSecondaryButtonStyle() }
}

/// An editable value in a group, laid out as `KitFieldRow` lays out a value: the label in a column
/// at the left, the field after it, so editing looks like the detail it changes. The focused row is
/// lightly shaded. `secure` hides the text behind an eye button; pass `revealed` to share that
/// state with the screen. `lines` makes the field grow with its text. `focusOnAppear` focuses a
/// row the user just added. `showsLabel: false` gives the field the full width, for notes under a
/// group title.
public struct KitInputRow<Accessory: View>: View {
    let label: String
    @Binding var text: String
    let prompt: String
    let secure: Bool
    let mono: Bool
    let lines: ClosedRange<Int>?
    let revealed: Binding<Bool>?
    let focusOnAppear: Bool
    let showsLabel: Bool
    let accessory: Accessory
    @FocusState private var focused: Bool
    @State private var localReveal = false

    public init(_ label: String, text: Binding<String>, prompt: String = "", secure: Bool = false, mono: Bool = false,
                lines: ClosedRange<Int>? = nil, revealed: Binding<Bool>? = nil, focusOnAppear: Bool = false,
                showsLabel: Bool = true, @ViewBuilder accessory: () -> Accessory) {
        self.label = label
        _text = text
        self.prompt = prompt
        self.secure = secure
        self.mono = mono
        self.lines = lines
        self.revealed = revealed
        self.focusOnAppear = focusOnAppear
        self.showsLabel = showsLabel
        self.accessory = accessory()
    }

    private var shown: Bool { revealed?.wrappedValue ?? localReveal }

    public var body: some View {
        HStack(alignment: lines == nil ? .center : .firstTextBaseline, spacing: 8) {
            if showsLabel {
                Text(label).font(.kitLabel).foregroundStyle(.secondary).lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(width: Kit.inputLabelWidth, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture { focused = true }
            }
            field
                .textFieldStyle(.plain)
                .font(mono ? .kitMono : .kitBody)
                .focused($focused)
                .frame(maxWidth: .infinity, alignment: .leading)
            accessory
            if secure {
                KitIconButton(shown ? .eyeSlash : .eye, help: shown ? "Hide" : "Show") {
                    if let revealed { revealed.wrappedValue.toggle() } else { localReveal.toggle() }
                }
            }
        }
        .padding(.leading, Kit.rowInset)
        .padding(.trailing, 8)
        .padding(.vertical, lines == nil ? 6 : 10)
        .frame(minHeight: Kit.fieldRowHeight)
        .background(focused ? Color.kitHover : .clear)
        .onAppear { if focusOnAppear { focused = true } }
    }

    /// The prompt is drawn here, in the tertiary colour: a plain field draws its own prompt as dark
    /// as the text.
    private var field: some View {
        Group {
            if secure && !shown {
                SecureField(text: $text, prompt: Text("")) { Text(label) }
            } else if let lines {
                TextField(text: $text, prompt: Text(""), axis: .vertical) { Text(label) }.lineLimit(lines)
            } else {
                TextField(text: $text, prompt: Text("")) { Text(label) }
            }
        }
        .overlay(alignment: lines == nil ? .leading : .topLeading) {
            if text.isEmpty && !prompt.isEmpty {
                Text(prompt).foregroundStyle(.tertiary).lineLimit(1).allowsHitTesting(false).accessibilityHidden(true)
            }
        }
    }
}

public extension KitInputRow where Accessory == EmptyView {
    init(_ label: String, text: Binding<String>, prompt: String = "", secure: Bool = false, mono: Bool = false,
         lines: ClosedRange<Int>? = nil, revealed: Binding<Bool>? = nil, focusOnAppear: Bool = false,
         showsLabel: Bool = true) {
        self.init(label, text: text, prompt: prompt, secure: secure, mono: mono, lines: lines, revealed: revealed,
                  focusOnAppear: focusOnAppear, showsLabel: showsLabel) { EmptyView() }
    }
}

/// Any control in an editing group, behind a label in the column `KitInputRow` uses, so pickers and
/// switches line up with the fields around them.
public struct KitLabeledRow<Content: View>: View {
    let label: String
    let content: Content

    public init(_ label: String, @ViewBuilder content: () -> Content) {
        self.label = label
        self.content = content()
    }

    public var body: some View {
        HStack(spacing: 8) {
            Text(label).font(.kitLabel).foregroundStyle(.secondary).lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: Kit.inputLabelWidth, alignment: .leading)
            HStack(spacing: 8) { content }.frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.leading, Kit.rowInset)
        .padding(.trailing, 12)
        .frame(minHeight: Kit.fieldRowHeight)
    }
}

/// The look of an action that adds or opens something in a group: an icon and a title where a row's
/// title starts. Use it as the label of a `Menu` with `KitRowButtonStyle`, or through `KitActionRow`.
public struct KitActionLabel: View {
    let title: String
    let icon: KitIcon

    public init(_ title: String, icon: KitIcon) {
        self.title = title
        self.icon = icon
    }

    public var body: some View {
        HStack(spacing: 8) {
            KitIconImage(icon, size: 12, weight: .semibold).foregroundStyle(.secondary).frame(width: 16)
            Text(title).font(.kitBody)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Kit.rowInset)
        .frame(maxWidth: .infinity, minHeight: Kit.fieldRowHeight, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// A whole row as a button: shaded on hover and press, dimmed when disabled.
public struct KitRowButtonStyle: ButtonStyle {
    public init() {}
    public func makeBody(configuration: Configuration) -> some View {
        KitRowButtonBody(configuration: configuration)
    }
}

private struct KitRowButtonBody: View {
    let configuration: ButtonStyleConfiguration
    @State private var hovering = false
    @Environment(\.isEnabled) private var enabled

    var body: some View {
        configuration.label
            .foregroundStyle(configuration.role == .destructive ? AnyShapeStyle(Color.red) : AnyShapeStyle(.primary))
            .background(Color.primary.opacity(configuration.isPressed ? 0.08 : hovering && enabled ? 0.045 : 0))
            .opacity(enabled ? 1 : 0.45)
            .onHover { hovering = $0 }
    }
}

/// An action in a group, such as Add website or Manage folders.
public struct KitActionRow: View {
    let title: String
    let icon: KitIcon
    let role: ButtonRole?
    let action: () -> Void

    public init(_ title: String, icon: KitIcon, role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.role = role
        self.action = action
    }

    public var body: some View {
        Button(role: role, action: action) { KitActionLabel(title, icon: icon) }
            .buttonStyle(KitRowButtonStyle())
    }
}
