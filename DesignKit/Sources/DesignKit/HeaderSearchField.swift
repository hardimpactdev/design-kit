import SwiftUI

/// An expanding header search capsule, including its close control. Opens focused;
/// Command-F focuses it and Escape clears and closes it, like `KitSearchField`.
/// This view supplies its own `KitToolbarGroup`; do not nest it in another group.
public struct KitHeaderSearchField: View {
    @Binding private var text: String
    private let prompt: String
    private let showsSeparator: Bool
    private let onClose: () -> Void
    @FocusState private var focused: Bool
    @Environment(\.kitToolbarHeight) private var height

    public init(text: Binding<String>, prompt: String = "Search", showsSeparator: Bool = true, onClose: @escaping () -> Void) {
        _text = text
        self.prompt = prompt
        self.showsSeparator = showsSeparator
        self.onClose = onClose
    }

    public var body: some View {
        KitToolbarGroup(showsSeparators: showsSeparator) {
            HStack(spacing: 8) {
                KitIconImage(.search, size: 14).foregroundStyle(.secondary)
                TextField(prompt, text: $text)
                    .textFieldStyle(.plain).font(.kitBody).focused($focused)
            }
            .padding(.leading, 9).padding(.trailing, 4)
            .frame(height: height - 4)
            KitToolbarButton(icon: .close, help: "Close search", action: close)
        }
        .onAppear { focused = true }
        #if os(macOS)
        .background {
            Button("Search") { focused = true }.keyboardShortcut("f")
                .opacity(0).frame(width: 0, height: 0)
        }
        .onExitCommand(perform: close)
        #endif
    }

    private func close() {
        text = ""
        focused = false
        onClose()
    }
}
