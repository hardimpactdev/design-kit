import SwiftUI

/// Pieces of the approval pop-ups: request panels that ask the person
/// to allow something, such as an SSH key, a passkey or a website.
public enum KitPopup {
    /// The corner radius of a pop-up that draws its own shape. Its window's layer uses it too.
    public static let cornerRadius: CGFloat = 20
}

/// The approval pop-ups' neutral surface: an opaque panel colour, a little lighter than
/// `kitSurface`.
public struct KitPopupBackground: View {
    @Environment(\.colorScheme) private var scheme
    public init() {}
    public var body: some View {
        scheme == .dark
            ? Color(.sRGB, red: 41/255, green: 41/255, blue: 44/255)
            : Color(.sRGB, red: 250/255, green: 250/255, blue: 251/255)
    }
}

public extension View {
    /// The approval pop-up's surface, rounded shape and 0.5 pt `kitBorder` hairline.
    func kitPopupSurface(cornerRadius: CGFloat = KitPopup.cornerRadius) -> some View {
        background(KitPopupBackground())
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(Color.kitBorder, lineWidth: 0.5)
                    .allowsHitTesting(false)
            }
    }
}

/// A pop-up's one close control: a quiet × at the top right, in place of the red traffic light.
/// It closes through the same path as Escape and Cancel.
public struct KitPopupCloseButton: View {
    let action: () -> Void
    @State private var hovering = false
    public static let size: CGFloat = 22
    /// From a centred panel's top-right corner.
    public static let cornerInset: CGFloat = 10

    public init(action: @escaping () -> Void) { self.action = action }

    public var body: some View {
        Button(action: action) {
            KitIconImage(.close, size: 10, weight: .semibold)
                .foregroundStyle(hovering ? AnyShapeStyle(.secondary) : AnyShapeStyle(.tertiary))
                .frame(width: Self.size, height: Self.size)
                .background(hovering ? Color.kitHover : .clear, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .help("Close")
        .accessibilityLabel("Close")
        .accessibilityIdentifier("popup-close")
    }
}
