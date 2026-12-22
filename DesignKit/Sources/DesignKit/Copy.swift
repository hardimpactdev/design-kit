import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// The copy icon that becomes a check once copied: the two glyphs crossfade,
/// the leaving one shrinking to half with a 2 pt blur to hide the seam. With a `title`, the word
/// after it swaps too ("Copy" rises 4 pt and out, "Copied" rises in from 4 pt below).
/// Use it in a row that copies as a whole; `KitCopyButton` wraps it in an icon button.
public struct KitCopyMorph: View {
    let copied: Bool
    let size: CGFloat
    let title: String?
    let copiedTitle: String

    public init(copied: Bool, size: CGFloat = 13, title: String? = nil, copiedTitle: String = "Copied") {
        self.copied = copied
        self.size = size
        self.title = title
        self.copiedTitle = copiedTitle
    }

    public var body: some View {
        HStack(spacing: 4) {
            ZStack {
                KitIconImage(.copy, size: size, weight: .medium).modifier(KitMorphEffect(hidden: copied))
                KitIconImage(.check, size: size, weight: .semibold).modifier(KitMorphEffect(hidden: !copied))
            }
            if let title {
                ZStack {
                    Text(title).modifier(KitWordSwap(hidden: copied, rise: -4))
                    Text(copiedTitle).modifier(KitWordSwap(hidden: !copied, rise: 4))
                }
                .font(.kitDetail)
                .fixedSize()
            }
        }
        .animation(Kit.Motion.base, value: copied)
        .accessibilityHidden(true)
    }
}

/// A word that leaves or arrives `rise` points off its line, blurred, as the copy label swaps.
struct KitWordSwap: ViewModifier {
    let hidden: Bool
    let rise: CGFloat

    func body(content: Content) -> some View {
        content
            .opacity(hidden ? 0 : 1)
            .offset(y: hidden ? rise : 0)
            .blur(radius: hidden ? 2 : 0)
    }
}

/// An icon button that copies `value` and confirms in place for 1.6 s with `KitCopyMorph`.
/// Drawn like `KitIconButton`. `onCopy` takes over when the app has its own clipboard rules.
public struct KitCopyButton: View {
    let value: String
    let help: String
    let size: CGFloat
    let title: String?
    let onCopy: ((String) -> Void)?
    let external: Binding<Bool>?
    let action: (() -> Void)?
    @State private var localCopied = false
    @State private var hovering = false

    public init(_ value: String, help: String = "Copy", size: CGFloat = 13, title: String? = nil,
                onCopy: ((String) -> Void)? = nil) {
        self.value = value
        self.help = help
        self.size = size
        self.title = title
        self.onCopy = onCopy
        external = nil
        action = nil
    }

    /// For a row that owns the copied state and the copy itself (`KitFieldRow`).
    init(copied: Binding<Bool>, help: String, size: CGFloat = 13, action: @escaping () -> Void) {
        value = ""
        self.help = help
        self.size = size
        title = nil
        onCopy = nil
        external = copied
        self.action = action
    }

    private var copied: Bool { external?.wrappedValue ?? localCopied }

    public var body: some View {
        Button {
            if let action {
                action()
            } else {
                if let onCopy { onCopy(value) } else { KitPasteboard.copy(value) }
                localCopied = true
            }
        } label: {
            KitCopyMorph(copied: copied, size: size, title: title)
                .padding(.horizontal, title == nil ? 0 : 6)
                #if os(iOS)
                .frame(minWidth: max(size + 11, 36), minHeight: max(size + 9, 36))
                #else
                .frame(minWidth: size + 11, minHeight: size + 9)
                #endif
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(hovering || copied ? HierarchicalShapeStyle.primary : .secondary)
        .background(hovering ? Color.kitHover : .clear, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
        .onHover { hovering = $0 }
        .help(copied ? "Copied" : help)
        .accessibilityLabel(copied ? "Copied" : help)
        .task(id: localCopied) {
            guard localCopied else { return }
            try? await Task.sleep(for: .seconds(1.6))
            localCopied = false
        }
    }
}

/// The general pasteboard, for components that copy without app rules.
enum KitPasteboard {
    static func copy(_ string: String) {
        #if os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(string, forType: .string)
        #else
        UIPasteboard.general.string = string
        #endif
    }
}
