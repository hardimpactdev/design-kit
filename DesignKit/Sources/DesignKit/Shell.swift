import SwiftUI

public extension Kit {
    /// The gap between the window's edge and the content container.
    static let shellInset: CGFloat = 4
    /// The height of a bar inside the content container: its centre lines up with the window
    /// controls and the sidebar's bar in the shell.
    static let containerBarHeight: CGFloat = barHeight - 2 * shellInset
}

/// The window as one frosted surface. The sidebar sits on it; the content sits in a rounded
/// container inset `Kit.shellInset` from the window's other edges. The same shell recurs in every app.
public struct KitShell<Sidebar: View, Content: View>: View {
    let sidebarWidth: CGFloat
    let sidebar: Sidebar
    let content: Content

    public init(sidebarWidth: CGFloat, @ViewBuilder sidebar: () -> Sidebar, @ViewBuilder content: () -> Content) {
        self.sidebarWidth = sidebarWidth
        self.sidebar = sidebar()
        self.content = content()
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Kit.Radius.container, style: .continuous)
        HStack(spacing: 0) {
            sidebar.frame(width: sidebarWidth)
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.kitContent)
                .clipShape(shape)
                .overlay(shape.strokeBorder(Color.kitSeparator, lineWidth: 0.5))
                .overlay {
                    shape.strokeBorder(Color.kitPanelHighlight, lineWidth: 1)
                        .opacity(0.75)
                        .mask(alignment: .top) {
                            LinearGradient(colors: [.white, .clear], startPoint: .top, endPoint: .bottom)
                                .frame(height: Kit.Radius.container * 2)
                        }
                        .allowsHitTesting(false)
                }
                .padding(.vertical, Kit.shellInset)
                .padding(.trailing, Kit.shellInset)
        }
        #if os(iOS)
        // The home indicator floats over the frame, as the Mac's window edge does, so the bottom gap
        // equals the side gap.
        .ignoresSafeArea(.container, edges: .bottom)
        #endif
        .kitFrosted()
    }
}

/// A line between columns inside the content container.
public struct KitColumnDivider: View {
    public init() {}
    public var body: some View {
        Rectangle().fill(Color.kitSeparator).frame(width: 0.5)
    }
}

/// Spacing in the shell's container uses two values:
/// - `columnMargin`: every box (a selected row, a group, a toolbar group, a search field) sits this
///   far from its column's edges and from the bar border above it.
/// - `rowInset`: the space inside a box. A selected row has it on all four sides.
/// So boxes line up at `columnMargin` and their text and icons at `columnMargin + rowInset`, in the
/// bars and below them, in every column.
public extension Kit {
    static let columnMargin: CGFloat = 12
    /// Where text and icons start in a column: a bar's title, and a row's content.
    static let columnContent: CGFloat = columnMargin + rowInset
    /// The height of a `KitToolbarGroup`: touch-sized on iOS.
    #if os(iOS)
    static let toolbarGroupHeight: CGFloat = 38
    #else
    static let toolbarGroupHeight: CGFloat = 30
    #endif
    /// The space above and below a toolbar group in a container bar.
    static let containerBarInset: CGFloat = (containerBarHeight - toolbarGroupHeight) / 2
}

public extension View {
    /// Puts `bar` above a scroll view on a frosted macOS backdrop, with the column-divider
    /// hairline. Content scrolls behind the material; titles and controls remain crisp.
    func kitTopBar<Bar: View>(@ViewBuilder _ bar: () -> Bar) -> some View {
        safeAreaInset(edge: .top, spacing: 0) {
            bar()
                .frame(maxWidth: .infinity)
                .background { KitHeaderSurface() }
                .overlay(alignment: .bottom) { Rectangle().fill(Color.kitSeparator).frame(height: 0.5) }
        }
    }
}

public extension View {
    /// Fades content into the column's bottom edge: the content colour at the edge, clear above.
    /// Give the content at least `height` of bottom padding so its end can scroll clear of it.
    func kitBottomFade(height: CGFloat = 28) -> some View {
        overlay(alignment: .bottom) {
            if height > 0 {
                LinearGradient(colors: [Color.kitContent.opacity(0), Color.kitContent], startPoint: .top, endPoint: .bottom)
                    .frame(height: height)
                    .allowsHitTesting(false)
            }
        }
    }
}
