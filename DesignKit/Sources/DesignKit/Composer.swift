import SwiftUI

/// A growing multi-line chat input (1 to `maxLines` lines, then scrolls) with leading and trailing
/// accessory slots, a send button that switches to a stop button while busy, and Liquid Glass
/// support. Pair with `.kitComposerBar` for keyboard-safe bottom placement.
public struct KitComposer<Leading: View, Trailing: View>: View {
    @Binding var text: String
    let placeholder: String
    let maxLines: Int
    let isBusy: Bool
    let canSend: Bool?
    let glass: Bool
    let onSend: () -> Void
    let onStop: (() -> Void)?
    let leading: Leading
    let trailing: Trailing

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.kitTheme) private var theme
    @FocusState private var focused: Bool

    public init(
        _ placeholder: String = "Message…",
        text: Binding<String>,
        maxLines: Int = 8,
        isBusy: Bool = false,
        canSend: Bool? = nil,
        glass: Bool = false,
        onSend: @escaping () -> Void,
        onStop: (() -> Void)? = nil,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.placeholder = placeholder
        _text = text
        self.maxLines = max(1, maxLines)
        self.isBusy = isBusy
        self.canSend = canSend
        self.glass = glass
        self.onSend = onSend
        self.onStop = onStop
        self.leading = leading()
        self.trailing = trailing()
    }

    private var hasText: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var sendEnabled: Bool {
        isEnabled && (canSend ?? hasText)
    }

    private var stopEnabled: Bool {
        isEnabled && onStop != nil
    }

    #if os(iOS)
    private var cornerRadius: CGFloat { 22 }
    private var buttonSize: CGFloat { 32 }
    private var iconSize: CGFloat { 13 }
    #else
    private var cornerRadius: CGFloat { 18 }
    private var buttonSize: CGFloat { 28 }
    private var iconSize: CGFloat { 12 }
    #endif

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        let row = HStack(alignment: .bottom, spacing: Kit.Space.m) {
            leading.frame(minHeight: buttonSize)

            TextField(placeholder, text: $text, axis: .vertical)
                .textFieldStyle(.plain)
                .font(.kitBody)
                .lineLimit(1...maxLines)
                .focused($focused)
                .padding(.vertical, Kit.Space.s)
                .frame(maxWidth: .infinity, minHeight: buttonSize, alignment: .leading)

            trailing.frame(minHeight: buttonSize)

            actionButton
        }
        .padding(.leading, Kit.Space.l)
        .padding(.trailing, Kit.Space.s)
        .padding(.vertical, Kit.Space.s)
        .opacity(isEnabled ? 1 : 0.55)

        if glass {
            row
                .glassEffect(.regular.interactive(), in: shape)
        } else {
            row
                .background(Color.kitSurface, in: shape)
                .overlay {
                    shape.strokeBorder(
                        focused ? Color.primary.opacity(0.35) : Color.kitBorder,
                        lineWidth: focused ? 1 : 0.5
                    )
                }
        }
    }

    private var actionButton: some View {
        Button {
            if isBusy {
                onStop?()
            } else if sendEnabled {
                onSend()
            }
        } label: {
            ZStack {
                Circle()
                    .fill(actionFill)
                    .frame(width: buttonSize, height: buttonSize)
                if isBusy {
                    KitIconImage(.stop, size: iconSize - 1)
                        .foregroundStyle(stopEnabled ? AnyShapeStyle(theme.onAccent) : AnyShapeStyle(.secondary))
                        .transition(.kitMorph)
                } else {
                    KitIconImage(.arrowUp, size: iconSize, weight: .semibold)
                        .foregroundStyle(sendEnabled ? AnyShapeStyle(theme.onAccent) : AnyShapeStyle(.secondary))
                        .transition(.kitMorph)
                }
            }
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(isBusy ? !stopEnabled : !sendEnabled)
        .animation(Kit.Motion.fast, value: isBusy)
        .animation(Kit.Motion.fast, value: sendEnabled)
        .accessibilityLabel(isBusy ? "Stop" : "Send")
    }

    private var actionFill: Color {
        if isBusy {
            return stopEnabled ? theme.accent : Color.kitTile
        }
        return sendEnabled ? theme.accent : Color.kitTile
    }
}

public extension KitComposer where Leading == EmptyView, Trailing == EmptyView {
    init(
        _ placeholder: String = "Message…",
        text: Binding<String>,
        maxLines: Int = 8,
        isBusy: Bool = false,
        canSend: Bool? = nil,
        glass: Bool = false,
        onSend: @escaping () -> Void,
        onStop: (() -> Void)? = nil
    ) {
        self.init(
            placeholder,
            text: text,
            maxLines: maxLines,
            isBusy: isBusy,
            canSend: canSend,
            glass: glass,
            onSend: onSend,
            onStop: onStop,
            leading: { EmptyView() },
            trailing: { EmptyView() }
        )
    }
}

public extension KitComposer where Trailing == EmptyView {
    init(
        _ placeholder: String = "Message…",
        text: Binding<String>,
        maxLines: Int = 8,
        isBusy: Bool = false,
        canSend: Bool? = nil,
        glass: Bool = false,
        onSend: @escaping () -> Void,
        onStop: (() -> Void)? = nil,
        @ViewBuilder leading: () -> Leading
    ) {
        self.init(
            placeholder,
            text: text,
            maxLines: maxLines,
            isBusy: isBusy,
            canSend: canSend,
            glass: glass,
            onSend: onSend,
            onStop: onStop,
            leading: leading,
            trailing: { EmptyView() }
        )
    }
}

public extension KitComposer where Leading == EmptyView {
    init(
        _ placeholder: String = "Message…",
        text: Binding<String>,
        maxLines: Int = 8,
        isBusy: Bool = false,
        canSend: Bool? = nil,
        glass: Bool = false,
        onSend: @escaping () -> Void,
        onStop: (() -> Void)? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(
            placeholder,
            text: text,
            maxLines: maxLines,
            isBusy: isBusy,
            canSend: canSend,
            glass: glass,
            onSend: onSend,
            onStop: onStop,
            leading: { EmptyView() },
            trailing: trailing
        )
    }
}

public extension View {
    /// Places a `KitComposer` in the bottom safe area so it stays above the software keyboard.
    /// Set `glass: true` when the composer floats over scrolled content with Liquid Glass.
    func kitComposerBar<Composer: View>(glass: Bool = false, @ViewBuilder content: () -> Composer) -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                if !glass {
                    Rectangle()
                        .fill(Color.kitSeparator)
                        .frame(height: 0.5)
                }
                content()
                    .padding(.horizontal, Kit.contentInset)
                    .padding(.vertical, Kit.Space.m)
            }
            .background {
                if !glass {
                    Color.kitContent.ignoresSafeArea(edges: .bottom)
                }
            }
        }
    }
}
