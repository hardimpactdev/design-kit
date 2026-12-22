import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Places an icon against the first line of the text next to it, in an `HStack` aligned on
/// `.firstTextBaseline`. The guides use the font's cap height (the visible top of the letters),
/// so the result holds for one line and for many.
public extension View {
    /// The icon's centre sits on the middle of the first line's capitals: notices, short rows.
    func kitCentredOnFirstLine(textSize: CGFloat) -> some View {
        let cap = Kit.capHeight(textSize)
        return alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + cap / 2 }
    }

    /// The icon's top edge sits on the top of the first line's capitals: feed rows with a tile
    /// and text that can run to several lines.
    func kitTopOnFirstLine(textSize: CGFloat) -> some View {
        let cap = Kit.capHeight(textSize)
        return alignmentGuide(.firstTextBaseline) { $0[.top] + cap }
    }
}

public extension Kit {
    /// The cap height of the system font at this size.
    static func capHeight(_ size: CGFloat) -> CGFloat {
        #if os(macOS)
        NSFont.systemFont(ofSize: size).capHeight
        #else
        UIFont.systemFont(ofSize: size).capHeight
        #endif
    }

    /// The point sizes behind `Font.kitLabel` and `Font.kitBody`, for the guides above.
    #if os(iOS)
    static let labelTextSize: CGFloat = 15
    static let bodyTextSize: CGFloat = 16
    #else
    static let labelTextSize: CGFloat = 13
    static let bodyTextSize: CGFloat = 14
    #endif
}
