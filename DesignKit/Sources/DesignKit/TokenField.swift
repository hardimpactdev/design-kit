import SwiftUI
#if os(macOS)
import AppKit
#endif

/// A list of short values edited in place: each value is a token, and a
/// field after the last one adds more. A comma or Return adds what was typed; a paste adds one
/// token per comma or line. Backspace in the empty field removes the last token, and each token's
/// context menu (a long press on iOS) removes that one. New tokens pop in.
/// Values are trimmed, and one already in the list (in any case) is not added again. The `token`
/// builder draws a token's content, so an app can add icons; `onSelect` makes tokens buttons.
/// Like `KitInputRow`, it fills a row in a group and is shaded while focused.
public struct KitTokenField<Token: View>: View {
    @Binding var tokens: [String]
    let prompt: String
    let onSelect: ((String) -> Void)?
    let token: (String) -> Token
    @State private var draft = ""
    @FocusState private var focused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    #if os(macOS)
    @State private var backspace: Any?
    #endif

    public init(tokens: Binding<[String]>, prompt: String = "Add…", onSelect: ((String) -> Void)? = nil,
                @ViewBuilder token: @escaping (String) -> Token) {
        _tokens = tokens
        self.prompt = prompt
        self.onSelect = onSelect
        self.token = token
    }

    public var body: some View {
        KitFlow(spacing: 6) {
            ForEach(tokens, id: \.self) { value in
                KitTokenChip(action: onSelect.map { select in { select(value) } }) { token(value) }
                    .contextMenu { Button("Remove", role: .destructive) { tokens.removeAll { $0 == value } } }
                    .transition(.asymmetric(insertion: reduceMotion ? .opacity : .scale(scale: 0.92).combined(with: .opacity),
                                            removal: .identity))
            }
            field.layoutValue(key: KitFlowFill.self, value: 120)
        }
        .padding(.horizontal, Kit.rowInset)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: Kit.fieldRowHeight, alignment: .leading)
        .background(focused ? Color.kitHover : .clear)
        .contentShape(Rectangle())
        .onTapGesture { focused = true }
        .animation(Kit.Motion.base, value: tokens)
    }

    private var field: some View {
        // Vertical and more than one line, so a pasted newline reaches the text (a one-line field
        // turns it into a space) and splits like a comma.
        TextField(text: $draft, prompt: Text(""), axis: .vertical) { Text(prompt) }
            .textFieldStyle(.plain)
            .font(.kitLabel)
            .lineLimit(1...3)
            .focused($focused)
            .frame(minHeight: KitTokenChip<Token>.height)
            .overlay(alignment: .leading) {
                if draft.isEmpty {
                    Text(prompt).font(.kitLabel).foregroundStyle(.tertiary).lineLimit(1)
                        .allowsHitTesting(false).accessibilityHidden(true)
                }
            }
            .onChange(of: draft) { _, value in
                if value.contains(where: { $0 == "," || $0.isNewline }) { add(value) }
            }
            .onSubmit { add(draft) }
            #if os(macOS)
            // The field editor takes Backspace before SwiftUI sees it, so watch the key while focused.
            .onChange(of: focused) { _, focused in watchBackspace(focused) }
            .onDisappear { watchBackspace(false) }
            #else
            .onKeyPress(.delete) {
                guard draft.isEmpty, !tokens.isEmpty else { return .ignored }
                tokens.removeLast()
                return .handled
            }
            #endif
    }

    #if os(macOS)
    private func watchBackspace(_ on: Bool) {
        if let backspace { NSEvent.removeMonitor(backspace) }
        backspace = nil
        guard on else { return }
        backspace = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            let plain = event.modifierFlags.intersection([.command, .option, .control, .shift]).isEmpty
            guard event.keyCode == 51, plain, draft.isEmpty, !tokens.isEmpty else { return event }
            tokens.removeLast()
            return nil
        }
    }
    #endif

    private func add(_ text: String) {
        var next = tokens
        for part in text.split(whereSeparator: { $0 == "," || $0.isNewline }) {
            let value = part.trimmingCharacters(in: .whitespaces)
            guard !value.isEmpty, !next.contains(where: { $0.caseInsensitiveCompare(value) == .orderedSame }) else { continue }
            next.append(value)
        }
        if next != tokens { tokens = next }
        draft = ""
    }
}

public extension KitTokenField where Token == Text {
    init(tokens: Binding<[String]>, prompt: String = "Add…", onSelect: ((String) -> Void)? = nil) {
        self.init(tokens: tokens, prompt: prompt, onSelect: onSelect) { Text(verbatim: $0) }
    }
}

/// One token: a capsule on `kitTile`, shaded on hover when it is a button.
struct KitTokenChip<Content: View>: View {
    let action: (() -> Void)?
    let content: Content
    @State private var hovering = false

    init(action: (() -> Void)?, @ViewBuilder content: () -> Content) {
        self.action = action
        self.content = content()
    }

    static var height: CGFloat { Kit.controlHeight - 2 }

    var body: some View {
        if let action {
            Button(action: action) { chip }
                .buttonStyle(.plain)
                .onHover { hovering = $0 }
        } else {
            chip
        }
    }

    private var chip: some View {
        HStack(spacing: 6) { content }
            .font(.kitLabel)
            .lineLimit(1)
            .padding(.horizontal, 10)
            .frame(height: Self.height)
            .background {
                Capsule().fill(Color.kitTile)
                Capsule().fill(Color.primary.opacity(hovering ? 0.05 : 0))
            }
            .contentShape(Capsule())
    }
}

/// The least width of a view in a `KitFlow` that takes the rest of its line, such as the field
/// after the tokens.
struct KitFlowFill: LayoutValueKey {
    static let defaultValue: CGFloat? = nil
}

/// Lays out views in lines that wrap, each line centred vertically.
struct KitFlow: Layout {
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(width: proposal.width ?? .infinity, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let frames = arrange(width: bounds.width, subviews: subviews).frames
        for (subview, frame) in zip(subviews, frames) {
            subview.place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY), proposal: ProposedViewSize(frame.size))
        }
    }

    private func arrange(width: CGFloat, subviews: Subviews) -> (frames: [CGRect], size: CGSize) {
        var lines: [[(index: Int, size: CGSize)]] = [[]]
        var x: CGFloat = 0
        for (index, subview) in subviews.enumerated() {
            let ideal = subview.sizeThatFits(.unspecified)
            var size = CGSize(width: min(subview[KitFlowFill.self] ?? ideal.width, width), height: ideal.height)
            if x > 0 && x + size.width > width {
                lines.append([])
                x = 0
            }
            if subview[KitFlowFill.self] != nil, width.isFinite { size.width = width - x }
            lines[lines.count - 1].append((index, size))
            x += size.width + spacing
        }

        var frames = Array(repeating: CGRect.zero, count: subviews.count)
        var y: CGFloat = 0
        var widest: CGFloat = 0
        for line in lines where !line.isEmpty {
            let height = line.map(\.size.height).max() ?? 0
            var x: CGFloat = 0
            for item in line {
                frames[item.index] = CGRect(x: x, y: y + (height - item.size.height) / 2, width: item.size.width, height: item.size.height)
                x += item.size.width + spacing
            }
            widest = max(widest, x - spacing)
            y += height + spacing
        }
        return (frames, CGSize(width: width.isFinite ? width : widest, height: max(0, y - spacing)))
    }
}
