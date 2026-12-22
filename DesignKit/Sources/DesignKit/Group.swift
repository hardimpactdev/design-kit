import SwiftUI

/// A group of rows on a lighter surface, with an optional title above and footer below.
/// Rows are separated by hairlines.
public struct KitGroup<Content: View>: View {
    let title: String?
    let footer: String?
    let surface: Color
    let content: Content

    public init(_ title: String? = nil, footer: String? = nil, surface: Color = .kitSurface, @ViewBuilder content: () -> Content) {
        self.title = title
        self.footer = footer
        self.surface = surface
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            if let title {
                Text(title).font(.kitLabel.weight(.semibold)).padding(.leading, Kit.rowInset)
            }
            Group(subviews: content) { subviews in
                VStack(spacing: 0) {
                    ForEach(subviews) { subview in
                        if subview.id != subviews.first?.id {
                            Rectangle().fill(Color.kitSeparator).frame(height: 0.5).padding(.leading, Kit.rowInset)
                        }
                        subview
                    }
                }
            }
            .background(surface)
            // Row highlights (hover, focus) follow the rounded corners.
            .clipShape(RoundedRectangle(cornerRadius: Kit.Radius.group, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Kit.Radius.group, style: .continuous)
                    .strokeBorder(Color.kitSeparator, lineWidth: 0.5)
            }
            if let footer {
                Text(footer).font(.kitDetail).foregroundStyle(.secondary).padding(.horizontal, Kit.rowInset)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// A settings row: title and optional detail on the left, one control on the right.
/// The same 12 pt above and below the text whether or not there is a detail line; one-line rows
/// are at least 44 pt high.
public struct KitRow<Trailing: View>: View {
    let title: String
    let detail: String?
    let trailing: Trailing

    public init(_ title: String, detail: String? = nil, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.detail = detail
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(spacing: 12) {
            KitRowText(title, detail: detail)
            Spacer(minLength: 8)
            trailing
        }
        .padding(.horizontal, Kit.rowInset)
        .padding(.vertical, 12)
        .frame(minHeight: Kit.rowHeight)
    }
}

/// A row's title and optional detail line, as `KitRow` and `KitDisclosure` stack them.
public struct KitRowText: View {
    let title: String
    let detail: String?

    public init(_ title: String, detail: String? = nil) {
        self.title = title
        self.detail = detail
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title).font(.kitBody)
            if let detail { Text(detail).font(.kitDetail).foregroundStyle(.secondary) }
        }
    }
}

/// A row in a group that shows more below it when clicked. The chevron turns a quarter, and the
/// content settles in from 4 pt above as it fades in; closing is instant. Pass `isExpanded` to
/// open or close it from the screen.
public struct KitDisclosure<Label: View, Content: View>: View {
    let isExpanded: Binding<Bool>?
    let label: Label
    let content: Content
    @State private var localExpanded = false
    @State private var hovering = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(isExpanded: Binding<Bool>? = nil, @ViewBuilder label: () -> Label, @ViewBuilder content: () -> Content) {
        self.isExpanded = isExpanded
        self.label = label()
        self.content = content()
    }

    private var expanded: Bool { isExpanded?.wrappedValue ?? localExpanded }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                if let isExpanded { isExpanded.wrappedValue.toggle() } else { localExpanded.toggle() }
            } label: {
                HStack(spacing: 8) {
                    label.frame(maxWidth: .infinity, alignment: .leading)
                    KitIconImage(.chevronRight, size: 11, weight: .semibold)
                        .foregroundStyle(.tertiary)
                        .rotationEffect(.degrees(expanded ? 90 : 0))
                }
                .padding(.horizontal, Kit.rowInset)
                .padding(.vertical, 8)
                .frame(minHeight: Kit.rowHeight)
                .background(hovering ? Color.kitHover : .clear)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .onHover { hovering = $0 }
            .accessibilityValue(expanded ? "Expanded" : "Collapsed")

            if expanded {
                VStack(alignment: .leading, spacing: 8) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Kit.rowInset)
                    .padding(.bottom, 12)
                    .transition(.asymmetric(insertion: reduceMotion ? .opacity : .opacity.combined(with: .offset(y: -4)),
                                            removal: .identity))
            }
        }
        .animation(Kit.Motion.base, value: expanded)
    }
}

public extension KitDisclosure where Label == KitRowText {
    init(_ title: String, detail: String? = nil, isExpanded: Binding<Bool>? = nil, @ViewBuilder content: () -> Content) {
        self.init(isExpanded: isExpanded, label: { KitRowText(title, detail: detail) }, content: content)
    }
}

/// A short notice in a group: an icon, one or two sentences, and an optional action on the right.
/// `tone` colours the icon only; the text stays primary.
public struct KitNotice<Action: View>: View {
    public enum Tone: Sendable { case info, warning, error }
    let icon: KitIcon
    let text: String
    let tone: Tone
    let action: Action

    public init(_ text: String, icon: KitIcon = .warning, tone: Tone = .info, @ViewBuilder action: () -> Action) {
        self.text = text
        self.icon = icon
        self.tone = tone
        self.action = action()
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            KitIconImage(icon, size: 13).foregroundStyle(iconTint)
                .kitCentredOnFirstLine(textSize: Kit.labelTextSize)
            Text(verbatim: text).font(.kitLabel).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            action
        }
        .padding(.horizontal, Kit.rowInset)
        .padding(.vertical, 11)
    }

    private var iconTint: Color {
        switch tone {
        case .info: .secondary
        case .warning: .kitWarningIcon
        case .error: .kitErrorText
        }
    }
}

public extension KitNotice where Action == EmptyView {
    init(_ text: String, icon: KitIcon = .warning, tone: Tone = .info) {
        self.init(text, icon: icon, tone: tone) { EmptyView() }
    }
}

/// A read-only value on the right of a `KitRow`, as System Settings shows facts.
public struct KitValue: View {
    let text: String
    public init(_ text: String) { self.text = text }
    public var body: some View {
        Text(verbatim: text).font(.kitBody).foregroundStyle(.secondary).textSelection(.enabled)
    }
}

/// A labelled value in a detail view. Click a copyable value on Mac or tap its row on iOS to
/// copy and confirm in place. Mac also shows a copy button on hover.
/// Secret rows hide the value behind dots and show an eye button. Always-visible controls (eye,
/// accessory) keep to the right edge; the hover-only copy button appears to their left.
/// Single-line monospaced values truncate in the middle, so keys show their start and end.
public struct KitFieldRow<Accessory: View>: View {
    let label: String
    let value: String
    let copyValue: String?
    let secret: Bool
    let mono: Bool
    let lines: Int
    let copyable: Bool
    let labelWidth: CGFloat
    let onCopy: ((String) -> Void)?
    let accessory: Accessory
    @State private var hovering = false
    @State private var revealed = false
    @State private var copied = false

    public init(_ label: String, value: String, copyValue: String? = nil, secret: Bool = false, mono: Bool = false,
                lines: Int = 1, copyable: Bool = true, labelWidth: CGFloat = Kit.labelWidth, onCopy: ((String) -> Void)? = nil,
                @ViewBuilder accessory: () -> Accessory) {
        self.label = label
        self.value = value
        self.copyValue = copyValue
        self.secret = secret
        self.mono = mono
        self.lines = lines
        self.copyable = copyable
        self.labelWidth = labelWidth
        self.onCopy = onCopy
        self.accessory = accessory()
    }

    private var shown: String { secret && !revealed ? "••••••••••••" : value }

    public var body: some View {
        HStack(alignment: lines > 1 ? .top : .center, spacing: 8) {
            Text(label).font(.kitLabel).foregroundStyle(.secondary).lineLimit(1).frame(width: labelWidth, alignment: .leading)
            #if os(macOS)
            if copyable {
                Button(action: copy) { valueLabel.contentShape(Rectangle()) }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(label): \(shown)")
                    .accessibilityHint("Copies \(label)")
                    .help("Copy \(label)")
            } else {
                valueLabel
            }
            #else
            valueLabel
            #endif
            #if os(macOS)
            if copyable {
                KitCopyButton(copied: $copied, help: "Copy") { copy() }
                    .opacity(hovering || copied ? 1 : 0)
            }
            #else
            if copyable && copied {
                KitCopyMorph(copied: true)
            }
            #endif
            accessory
            if secret {
                KitIconButton(revealed ? .eyeSlash : .eye, help: revealed ? "Hide" : "Show") { revealed.toggle() }
            }
        }
        .padding(.leading, Kit.rowInset)
        .padding(.trailing, 8)
        .padding(.vertical, lines > 1 ? 8 : 6)
        .frame(minHeight: Kit.fieldRowHeight)
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
        #if os(iOS)
        // Touch has no hover: a tap on the row copies, and the row confirms in place.
        .onTapGesture { if copyable { copy() } }
        .accessibilityAddTraits(copyable ? .isButton : [])
        .accessibilityHint(copyable ? "Copies \(label)" : "")
        #endif
        .animation(Kit.Motion.base, value: copied)
        .task(id: copied) {
            guard copied else { return }
            try? await Task.sleep(for: .seconds(1.6))
            copied = false
        }
    }

    private var valueLabel: some View {
        Text(shown)
            .font(mono ? .kitMono : .kitBody)
            .lineLimit(lines)
            .truncationMode(mono && lines == 1 ? .middle : .tail)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Copies through `onCopy` when the app has its own clipboard rules (expiry, concealed type),
    /// else to the general pasteboard.
    private func copy() {
        if let onCopy { onCopy(copyValue ?? value) } else { KitPasteboard.copy(copyValue ?? value) }
        copied = true
    }
}

public extension KitFieldRow where Accessory == EmptyView {
    init(_ label: String, value: String, copyValue: String? = nil, secret: Bool = false, mono: Bool = false,
         lines: Int = 1, copyable: Bool = true, labelWidth: CGFloat = Kit.labelWidth, onCopy: ((String) -> Void)? = nil) {
        self.init(label, value: value, copyValue: copyValue, secret: secret, mono: mono, lines: lines,
                  copyable: copyable, labelWidth: labelWidth, onCopy: onCopy) { EmptyView() }
    }
}
