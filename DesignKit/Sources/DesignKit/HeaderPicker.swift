import SwiftUI

/// A selection menu inside a `KitToolbarGroup`. The group supplies Liquid Glass;
/// this control supplies the selected title, Heroicons chevrons and native menu.
/// Use `KitPicker` for form rows. Keep header choices short so the group fits.
public struct KitToolbarPicker<Value: Hashable>: View {
    @Binding private var selection: Value
    private let options: [(value: Value, title: String)]
    @State private var hovering = false
    @Environment(\.kitToolbarHeight) private var height

    public init(selection: Binding<Value>, options: [(value: Value, title: String)]) {
        _selection = selection
        self.options = options
    }

    public var body: some View {
        Menu {
            ForEach(options.indices, id: \.self) { index in
                let option = options[index]
                Button { selection = option.value } label: {
                    if option.value == selection {
                        Label(option.title, systemImage: "checkmark")
                    } else {
                        Text(option.title)
                    }
                }
            }
        } label: {
            HStack(spacing: 6) {
                Text(options.first { $0.value == selection }?.title ?? "").font(.kitButton)
                KitIconImage(.upDown, size: 10, weight: .semibold).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 11)
            .frame(height: height - 4)
            .foregroundStyle(.primary)
            .background(hovering ? Color.kitHover : .clear, in: Capsule())
            .contentShape(Capsule())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .onHover { hovering = $0 }
    }
}
