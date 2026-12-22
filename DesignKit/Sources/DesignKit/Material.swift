import SwiftUI
#if os(macOS)
import AppKit

/// The system's frosted material behind a view (`NSVisualEffectView`).
public struct KitMaterial: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blending: NSVisualEffectView.BlendingMode
    var state: NSVisualEffectView.State

    public init(_ material: NSVisualEffectView.Material = .sidebar,
                blending: NSVisualEffectView.BlendingMode = .behindWindow,
                state: NSVisualEffectView.State = .followsWindowActiveState) {
        self.material = material
        self.blending = blending
        self.state = state
    }

    public func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        updateNSView(view, context: context)
        return view
    }

    public func updateNSView(_ view: NSVisualEffectView, context: Context) {
        view.material = material
        view.blendingMode = blending
        view.state = state
    }
}

public extension View {
    /// One frosted surface from edge to edge: the system material plus a neutral tint.
    func kitFrosted(tint: Color = .kitSidebarTint, state: NSVisualEffectView.State = .followsWindowActiveState) -> some View {
        background {
            ZStack {
                KitMaterial(.sidebar, state: state)
                tint
            }
            .ignoresSafeArea()
        }
    }
}

#else
public extension View {
    /// One frosted surface: the system material plus a neutral tint.
    func kitFrosted(tint: Color = .kitSidebarTint) -> some View {
        background { ZStack { Rectangle().fill(.regularMaterial); tint }.ignoresSafeArea() }
    }
}
#endif

public extension View {
    /// Fades scrolled content out under a column's top bar instead of cutting it off.
    /// Apply it to a `ScrollView`; the fade appears only once the content has moved.
    func kitScrollFade(height: CGFloat = 14) -> some View {
        modifier(KitScrollFade(height: height))
    }
}

private struct KitScrollFade: ViewModifier {
    let height: CGFloat
    @State private var scrolled = false

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y + $0.contentInsets.top > 0.5 } action: { _, value in
                withAnimation(Kit.Motion.fast) { scrolled = value }
            }
            .mask {
                VStack(spacing: 0) {
                    LinearGradient(colors: [scrolled ? .clear : .black, .black], startPoint: .top, endPoint: .bottom)
                        .frame(height: height)
                    Rectangle()
                }
            }
    }
}

/// A vertical hairline between columns.
public struct KitHairline: View {
    public init() {}
    public var body: some View {
        Rectangle().fill(Color.kitDivider).frame(width: 0.5).ignoresSafeArea()
    }
}
