import SwiftUI

/// A key or a shortcut as small key caps on `kitTile`, for hints and the shortcut recorder.
/// Spaces split keys ("⌥ ⌥"), modifier glyphs split from the key after them ("⌃⌥Space"), and
/// Left or Right stays on the key it names ("Right ⌥").
public struct KitKeyCap: View {
    let keys: [String]

    public init(_ shortcut: String) {
        keys = Self.keys(in: shortcut)
    }

    public init(keys: [String]) {
        self.keys = keys
    }

    public var body: some View {
        HStack(spacing: 3) {
            ForEach(keys.indices, id: \.self) { index in
                let shape = RoundedRectangle(cornerRadius: 5, style: .continuous)
                Text(verbatim: keys[index])
                    .font(.kitDetail.weight(.medium))
                    .lineLimit(1)
                    .padding(.horizontal, 5)
                    .frame(minWidth: Self.height, minHeight: Self.height)
                    .background(Color.kitTile, in: shape)
                    // The lower edge of a key, as a hairline inside the cap.
                    .overlay(alignment: .bottom) { Rectangle().fill(Color.kitBorder).frame(height: 0.5) }
                    .clipShape(shape)
            }
        }
        .fixedSize()
        .accessibilityElement()
        .accessibilityLabel(keys.map(Self.spoken).joined(separator: " "))
    }

    #if os(iOS)
    static let height: CGFloat = 22
    #else
    static let height: CGFloat = 20
    #endif

    static let modifiers: Set<Character> = ["⌃", "⌥", "⇧", "⌘"]

    static func keys(in shortcut: String) -> [String] {
        var keys: [String] = []
        var side: String?
        for word in shortcut.split(separator: " ") {
            if word == "Left" || word == "Right" {
                side = String(word)
                continue
            }
            var parts: [String] = []
            var rest = word
            while let first = rest.first, modifiers.contains(first), rest.count > 1 {
                parts.append(String(first))
                rest = rest.dropFirst()
            }
            parts.append(String(rest))
            if let named = side {
                parts[0] = named + " " + parts[0]
                side = nil
            }
            keys += parts
        }
        if let side { keys.append(side) }
        return keys
    }

    private static func spoken(_ key: String) -> String {
        key.replacingOccurrences(of: "⌃", with: "Control").replacingOccurrences(of: "⌥", with: "Option")
            .replacingOccurrences(of: "⇧", with: "Shift").replacingOccurrences(of: "⌘", with: "Command")
    }
}
