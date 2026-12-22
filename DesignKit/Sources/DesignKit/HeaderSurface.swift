import SwiftUI

/// The shared backdrop for fixed headers and sheet footers. The material samples content inside
/// the window; the tint softens its color without blurring the title, controls, or separator.
public struct KitHeaderSurface: View {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    public init() {}

    public var body: some View {
        #if os(macOS)
        ZStack {
            if reduceTransparency {
                Color.kitContent
            } else {
                KitMaterial(.hudWindow, blending: .withinWindow, state: .active)
                Color.kitContent.opacity(0.50)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        #else
        Color.kitContent
        #endif
    }
}
