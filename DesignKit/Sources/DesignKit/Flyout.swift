#if os(macOS)
import AppKit
import SwiftUI

public extension Kit {
    /// The panel that drops down from a menu-bar icon.
    enum Flyout {
        public static let width: CGFloat = 360
        /// Align row icons with the header control centers.
        public static let controlWidth = Kit.toolbarGroupHeight
        /// The default height, and the most a flyout grows to. Smaller screens cap it lower.
        public static let height: CGFloat = 620
        /// Only used where the flyout draws its own shape (a borderless `NSPanel`).
        public static let cornerRadius: CGFloat = 16
        /// Space under the last row, so the end of the list scrolls clear of the bottom fade.
        public static let bottomPadding: CGFloat = 28
    }
}

/// A menu-bar flyout: a fixed header above a list that scrolls under it.
///
/// - The header is `Kit.containerBarHeight` high. Its frosted surface (`KitHeaderSurface`)
///   fades in once content scrolls under it; the hairline stays visible.
/// - There is no progressive blur. The only edge effect is a soft `kitBottomFade()`.
/// - The leading header content is a title (`KitFlyout("Annotations")`) or any view, for example a
///   `KitToolbarGroup` around a `KitGlassSegmented`. Trailing `actions` go in one glass
///   `KitToolbarGroup`, usually a single `KitToolbarMenu` ("…").
/// - Put rows (`KitFlyoutRow`) in the content, with full-width hairlines between them.
///
/// The flyout is 360 pt wide. By default it is `Kit.Flyout.height` high. With `fitsContent` it is
/// as high as its content, up to that height.
///
///     KitFlyout("Annotations") {
///         KitToolbarMenu { Button("Settings…") {} }
///     } content: {
///         KitFlyoutSection("Today", first: true) {
///             KitFlyoutRow("Fix the header", detail: "Safari · Notes") { KitInstalledAppIcon("com.apple.Safari") }
///                 trailing: { KitIconImage(.done, size: 12) }
///         }
///     }
public struct KitFlyout<Leading: View, Actions: View, Content: View>: View {
    private let height: CGFloat
    private let fitsContent: Bool
    private let cornerRadius: CGFloat
    private let leading: Leading
    private let actions: Actions
    private let content: Content

    @State private var scrolled = false
    @State private var contentHeight = Kit.Flyout.height - Kit.containerBarHeight

    /// - Parameters:
    ///   - height: The height, and the most a `fitsContent` flyout grows to.
    ///   - fitsContent: Shrink to the content when it is shorter than `height`.
    ///   - cornerRadius: The corners the flyout clips to, with a hairline border. Pass 0 where the
    ///     host window already clips and outlines it (`MenuBarExtra`).
    public init(
        height: CGFloat = Kit.Flyout.height,
        fitsContent: Bool = false,
        cornerRadius: CGFloat = Kit.Flyout.cornerRadius,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder actions: () -> Actions,
        @ViewBuilder content: () -> Content
    ) {
        self.height = height
        self.fitsContent = fitsContent
        self.cornerRadius = cornerRadius
        self.leading = leading()
        self.actions = actions()
        self.content = content()
    }

    public var body: some View {
        KitScrollView {
            VStack(alignment: .leading, spacing: 0) { content }
                .padding(.bottom, Kit.Flyout.bottomPadding)
                // A lazy stack re-estimates its height while it scrolls. Stop at the limit, so that
                // does not resize the window on every scroll step.
                .onGeometryChange(for: CGFloat.self) { min($0.size.height, height) } action: { contentHeight = $0 }
        }
        .scrollIndicators(.never)
        // The list starts below the header and scrolls behind its frosted surface.
        .contentMargins(.top, Kit.containerBarHeight, for: .scrollContent)
        .kitBottomFade()
        // The surface shows once content scrolls under it; the header line stays visible.
        .onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y + $0.contentInsets.top > 1 } action: { _, value in
            withAnimation(Kit.Motion.fast) { scrolled = value }
        }
        .overlay(alignment: .top) {
            header
                .background { KitHeaderSurface().opacity(scrolled ? 1 : 0) }
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Color.kitSeparator).frame(height: 0.5)
                }
        }
        .frame(width: Kit.Flyout.width, height: resolvedHeight)
        .background(Color.kitContent)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay {
            if cornerRadius > 0 {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Color.kitSeparator, lineWidth: 0.5)
            }
        }
    }

    private var resolvedHeight: CGFloat {
        let limit = min(height, (NSScreen.main?.visibleFrame.height ?? height) - 24)
        return fitsContent ? min(Kit.containerBarHeight + contentHeight, limit) : limit
    }

    /// The title starts where row text starts; the actions sit `columnMargin` from the edge.
    private var header: some View {
        HStack(spacing: Kit.Space.m) {
            leading.frame(maxWidth: .infinity, alignment: .leading)
            if Actions.self != EmptyView.self { KitToolbarGroup { actions }.frame(minWidth: Kit.Flyout.controlWidth) }
        }
        .padding(.horizontal, Kit.columnMargin)
        .frame(height: Kit.containerBarHeight)
    }
}

/// Without trailing actions.
public extension KitFlyout where Actions == EmptyView {
    init(
        height: CGFloat = Kit.Flyout.height,
        fitsContent: Bool = false,
        cornerRadius: CGFloat = Kit.Flyout.cornerRadius,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder content: () -> Content
    ) {
        self.init(height: height, fitsContent: fitsContent, cornerRadius: cornerRadius,
                  leading: leading, actions: { EmptyView() }, content: content)
    }
}

/// A plain title in the header.
public extension KitFlyout where Leading == KitFlyoutTitle {
    init(
        _ title: String,
        height: CGFloat = Kit.Flyout.height,
        fitsContent: Bool = false,
        cornerRadius: CGFloat = Kit.Flyout.cornerRadius,
        @ViewBuilder actions: () -> Actions,
        @ViewBuilder content: () -> Content
    ) {
        self.init(height: height, fitsContent: fitsContent, cornerRadius: cornerRadius,
                  leading: { KitFlyoutTitle(title) }, actions: actions, content: content)
    }
}

public extension KitFlyout where Leading == KitFlyoutTitle, Actions == EmptyView {
    init(
        _ title: String,
        height: CGFloat = Kit.Flyout.height,
        fitsContent: Bool = false,
        cornerRadius: CGFloat = Kit.Flyout.cornerRadius,
        @ViewBuilder content: () -> Content
    ) {
        self.init(height: height, fitsContent: fitsContent, cornerRadius: cornerRadius,
                  leading: { KitFlyoutTitle(title) }, content: content)
    }
}

/// The header title: `kitTitle`, starting where row text starts.
public struct KitFlyoutTitle: View {
    let title: String
    public init(_ title: String) { self.title = title }

    public var body: some View {
        Text(title)
            .font(.kitTitle)
            .lineLimit(1)
            .padding(.leading, Kit.rowInset)
            .accessibilityAddTraits(.isHeader)
    }
}

/// A labelled group of rows, such as "Today". Mark the first one `first` to keep the list's top
/// gap small; later ones start `Kit.Space.xxl` lower.
public struct KitFlyoutSection<Content: View>: View {
    let title: String
    let first: Bool
    let content: Content

    public init(_ title: String, first: Bool = false, @ViewBuilder content: () -> Content) {
        self.title = title
        self.first = first
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: title)
                .font(.kitSection)
                .foregroundStyle(.secondary)
                .padding(.leading, Kit.rowInset)
                .padding(.top, first ? 2 : Kit.Space.xxl)
                .padding(.bottom, Kit.Space.xs)
                .accessibilityAddTraits(.isHeader)
            content
        }
    }
}

/// One row of a flyout list: a leading icon (optional), a title of up to two lines, an optional
/// detail line and a trailing mark. The whole row is the button and shows `kitHover` under the pointer.
public struct KitFlyoutRow<Leading: View, Trailing: View>: View {
    let title: String
    let detail: String?
    let titleLines: Int
    let action: () -> Void
    let leading: Leading
    let trailing: Trailing
    @State private var hovering = false

    public init(
        _ title: String,
        detail: String? = nil,
        titleLines: Int = 2,
        action: @escaping () -> Void = {},
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = title
        self.detail = detail
        self.titleLines = titleLines
        self.action = action
        self.leading = leading()
        self.trailing = trailing()
    }

    public var body: some View {
        Button(action: action) {
            HStack(alignment: .flyoutCapTop, spacing: Kit.Space.m) {
                if Leading.self != EmptyView.self {
                    leading.frame(width: Kit.Flyout.controlWidth)
                        .alignmentGuide(.flyoutCapTop) { $0[.top] + 1.5 }
                }
                VStack(alignment: .leading, spacing: Kit.Space.xs) {
                    Text(title)
                        .font(.kitBody)
                        .foregroundStyle(.primary)
                        .lineLimit(titleLines)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if let detail, !detail.isEmpty {
                        Text(detail).font(.kitDetail).foregroundStyle(.secondary).lineLimit(1)
                    }
                }
                .alignmentGuide(.flyoutCapTop) { $0[.firstTextBaseline] - NSFont.systemFont(ofSize: 14).capHeight }
                trailing.foregroundStyle(.secondary).frame(width: Kit.Flyout.controlWidth)
                    .alignmentGuide(.flyoutCapTop) { $0[.top] }
            }
            .padding(.horizontal, Kit.columnMargin)
            // Without a leading column, text starts where the header title starts.
            .padding(.leading, Leading.self == EmptyView.self ? Kit.rowInset : 0)
            .padding(.vertical, Kit.rowInset)
            .background(hovering ? Color.kitHover : .clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
    }
}

/// Without a leading column, for lists where every row is the same kind of thing.
public extension KitFlyoutRow where Leading == EmptyView {
    init(
        _ title: String,
        detail: String? = nil,
        titleLines: Int = 2,
        action: @escaping () -> Void = {},
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(title, detail: detail, titleLines: titleLines, action: action,
                  leading: { EmptyView() }, trailing: trailing)
    }
}

public extension KitFlyoutRow where Trailing == EmptyView {
    init(
        _ title: String,
        detail: String? = nil,
        titleLines: Int = 2,
        action: @escaping () -> Void = {},
        @ViewBuilder leading: () -> Leading
    ) {
        self.init(title, detail: detail, titleLines: titleLines, action: action,
                  leading: leading, trailing: { EmptyView() })
    }
}

/// An installed app's icon in a 26 pt tile, or a quiet tile when the app is not installed. macOS
/// icons carry a margin around their shape, so the icon is scaled up to fill the tile.
public struct KitInstalledAppIcon: View {
    let bundleIdentifier: String
    let size: CGFloat

    /// Keeps misses too, so an app that is not installed is looked up once.
    @MainActor private static var cache: [String: NSImage?] = [:]

    public init(_ bundleIdentifier: String, size: CGFloat = 26) {
        self.bundleIdentifier = bundleIdentifier
        self.size = size
    }

    private var image: NSImage? {
        if let cached = Self.cache[bundleIdentifier] { return cached }
        let url = bundleIdentifier.isEmpty ? nil : NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier)
        let image = url.map { NSWorkspace.shared.icon(forFile: $0.path) }
        Self.cache[bundleIdentifier] = image
        return image
    }

    public var body: some View {
        Group {
            if let image {
                Image(nsImage: image).resizable().interpolation(.high).scaledToFit().scaleEffect(1.18)
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: size * 0.24, style: .continuous).fill(Color.kitTile)
                    KitIconImage(.allItems, size: size / 2).foregroundStyle(.secondary)
                }
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
private extension VerticalAlignment {
    enum FlyoutCapTop: AlignmentID {
        static func defaultValue(in context: ViewDimensions) -> CGFloat { context[.top] }
    }
    static let flyoutCapTop = VerticalAlignment(FlyoutCapTop.self)
}
#endif
