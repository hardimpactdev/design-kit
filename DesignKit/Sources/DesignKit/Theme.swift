import SwiftUI

/// The one appearance shared by every app. Content and semantic status colors are independent.
public struct KitTheme {
    public let accent: Color = .kitInk
    public let onAccent: Color = .kitOnInk
    public let selection: Color = .kitSelection

    private init() {}

    public static var neutral: KitTheme { KitTheme() }
}

public extension EnvironmentValues {
    @Entry var kitTheme: KitTheme = .neutral
}

public extension View {
    /// Apply the fixed neutral appearance to native controls at each hosted root.
    /// There is no stored preference or per-app configuration.
    func kitAppearance() -> some View {
        tint(KitTheme.neutral.accent)
    }
}
