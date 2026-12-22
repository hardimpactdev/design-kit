import SwiftUI

/// A vertical scroll view that can render DesignKit's shared glass edges on macOS.
/// Without `kitGlassScroll` it behaves as an ordinary ScrollView. iOS remains native.
public struct KitScrollView<Content: View>: View {
    private let content: Content
    @Environment(\.kitGlassEdges) private var edges
    @State private var viewport = CGSize.zero

    public init(@ViewBuilder content: () -> Content) { self.content = content() }

    public var body: some View {
        let configuration = edges
        let viewportSize = viewport
        ScrollView {
            #if os(macOS)
            if let configuration {
                content
                    .background(Color.kitContent)
                    .compositingGroup()
                    .visualEffect { effect, geometry in
                        let origin = geometry.frame(in: .scrollView).origin
                        return effect
                            .layerEffect(configuration.shader(origin: origin, viewport: viewportSize, horizontal: true),
                                         maxSampleOffset: CGSize(width: 18, height: 0))
                            .layerEffect(configuration.shader(origin: origin, viewport: viewportSize, horizontal: false),
                                         maxSampleOffset: CGSize(width: 0, height: 18))
                    }
                    // Preserve the second pass's edge alpha when flattening the content.
                    .drawingGroup()
            } else {
                content
            }
            #else
            content
            #endif
        }
        .onGeometryChange(for: CGSize.self) { $0.size } action: { viewport = $0 }
    }
}

public extension View {
    /// Floating bars with progressive scroll edges. Apply to KitScrollView on macOS;
    /// iOS also supports the system ScrollView and keeps native safeAreaBar soft edges.
    func kitGlassScroll<Top: View, Bottom: View>(
        @ViewBuilder topBar: () -> Top,
        @ViewBuilder bottomBar: () -> Bottom
    ) -> some View {
        modifier(KitGlassScroll(topBar: topBar(), bottomBar: bottomBar()))
    }

    func kitGlassScroll<Top: View>(@ViewBuilder topBar: () -> Top) -> some View {
        modifier(KitGlassScroll(topBar: topBar(), bottomBar: EmptyView()))
    }
}

private struct GlassEdges: Equatable, Sendable {
    var topActive = false
    var bottomActive = false

    #if os(macOS)
    func shader(origin: CGPoint, viewport: CGSize, horizontal: Bool) -> Shader {
        ShaderLibrary.bundle(.module).progressiveScrollBlur(
            .boundingRect, .float2(origin), .float2(viewport),
            .float(topActive ? 1 : 0), .float(bottomActive ? 1 : 0),
            .float2(horizontal ? 1 : 0, horizontal ? 0 : 1))
    }
    #endif
}

private extension EnvironmentValues {
    @Entry var kitGlassEdges: GlassEdges? = nil
}

private struct KitGlassScroll<Top: View, Bottom: View>: ViewModifier {
    let topBar: Top
    let bottomBar: Bottom
    @State private var edges = GlassEdges()

    func body(content: Content) -> some View {
        bars(content)
            #if os(macOS)
            .environment(\.kitGlassEdges, edges)
            .scrollEdgeEffectHidden(true, for: .vertical)
            #else
            .scrollEdgeEffectStyle(.soft, for: .vertical)
            .scrollEdgeEffectHidden(!edges.topActive, for: .top)
            #endif
            .onScrollGeometryChange(for: ActiveEdges.self) { geometry in
                ActiveEdges(top: geometry.contentOffset.y + geometry.contentInsets.top > 1,
                            bottom: geometry.contentOffset.y + geometry.containerSize.height
                                < geometry.contentSize.height + geometry.contentInsets.bottom - 1)
            } action: { _, active in
                edges.topActive = active.top
                edges.bottomActive = active.bottom && Bottom.self != EmptyView.self
            }
    }

    private struct ActiveEdges: Equatable { let top: Bool; let bottom: Bool }

    @ViewBuilder private func bars(_ content: Content) -> some View {
        if Bottom.self == EmptyView.self {
            content.safeAreaBar(edge: .top, spacing: 0) { topBar }
        } else {
            content
                .safeAreaBar(edge: .top, spacing: 0) { topBar }
                .safeAreaBar(edge: .bottom, spacing: 0) { bottomBar }
        }
    }
}
