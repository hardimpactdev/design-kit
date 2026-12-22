import SwiftUI

/// Spacing, radii and motion shared by every app. Text uses the `Font.kit…` styles below.
/// Icons are Heroicons mini solid icons through `KitIcon`; outlines read too thin at these sizes.
public enum Kit {
    public enum Space {
        public static let xxs: CGFloat = 2
        public static let xs: CGFloat = 4
        public static let s: CGFloat = 6
        public static let m: CGFloat = 8
        public static let l: CGFloat = 12
        public static let xl: CGFloat = 16
        public static let xxl: CGFloat = 20
        public static let xxxl: CGFloat = 24
    }

    /// Every app's main window opens at this size and can't get smaller than `windowMinSize`.
    public static let windowSize = CGSize(width: 900, height: 600)
    public static let windowMinSize = CGSize(width: 900, height: 560)
    /// The corner radius of a macOS 26 window, measured. Shapes near the window's edge share its centre.
    public static let windowRadius: CGFloat = 18
    /// How far sidebar rows sit from the window's side and bottom edges.
    public static let sidebarInset: CGFloat = 10

    public enum Radius {
        /// List rows and sidebar rows: concentric with the window corner at `sidebarInset`.
        public static let row: CGFloat = windowRadius - sidebarInset
        public static let control: CGFloat = 6
        /// The content container in a `KitShell`, concentric with the window's corners.
        public static let container: CGFloat = windowRadius - shellInset
        #if os(iOS)
        public static let group: CGFloat = 14
        #else
        public static let group: CGFloat = 9
        #endif
    }

    /// Ease-out for anything that enters or responds; everything under 300 ms.
    public enum Motion {
        public static let fast = Animation.timingCurve(0.23, 1, 0.32, 1, duration: 0.12)
        public static let base = Animation.timingCurve(0.23, 1, 0.32, 1, duration: 0.18)
        public static let slow = Animation.timingCurve(0.23, 1, 0.32, 1, duration: 0.24)
    }

    /// The widest a column of groups gets on a page (settings), centred.
    public static let readableWidth: CGFloat = 660
    #if os(iOS)
    // Touch sizes: rows reach 48 pt, controls grow to match.
    public static let contentInset: CGFloat = 16
    public static let rowInset: CGFloat = 16
    public static let labelWidth: CGFloat = 104
    public static let inputLabelWidth: CGFloat = 120
    /// The least height of a field row, and of a settings row with a control.
    public static let fieldRowHeight: CGFloat = 48
    public static let rowHeight: CGFloat = 52
    public static let controlHeight: CGFloat = 34
    public static let prominentHeight: CGFloat = 50
    #else
    /// The left edge of content in a column: titles, groups and headers all start here.
    public static let contentInset: CGFloat = 20
    /// The inset of text inside a group: rows, and the group's title and footer above and below it.
    public static let rowInset: CGFloat = 12
    /// Width of the label column in field rows.
    public static let labelWidth: CGFloat = 96
    /// Width of the label column in editing rows, which name every field a record has
    /// ("Expiration month"). Longer labels wrap to a second line.
    public static let inputLabelWidth: CGFloat = 120
    /// The least height of a field row, and of a settings row with a control.
    public static let fieldRowHeight: CGFloat = 38
    public static let rowHeight: CGFloat = 44
    /// Buttons and selects in rows; the one prominent action.
    public static let controlHeight: CGFloat = 28
    public static let prominentHeight: CGFloat = 30
    public static let switchSize = CGSize(width: 42, height: 19)
    #endif
    /// Height of the bar at the top of each column. The window controls sit centred in it. Inside the
    /// shell's container it leaves a 30 pt toolbar group `columnMargin` above and below.
    public static let barHeight: CGFloat = 62
    /// The window controls: left edge of the close button, and the vertical centre of all three.
    public static let trafficLights = CGPoint(x: 20, y: barHeight / 2)
}

public extension Font {
    #if os(iOS)
    static var kitBody: Font { .system(size: 16) }
    static var kitTitle: Font { .system(size: 17, weight: .semibold) }
    static var kitHeading: Font { .system(size: 22, weight: .semibold) }
    static var kitLabel: Font { .system(size: 15) }
    static var kitButton: Font { .system(size: 15, weight: .medium) }
    static var kitDetail: Font { .system(size: 13) }
    static var kitSection: Font { .system(size: 13, weight: .semibold) }
    static var kitMono: Font { .system(size: 15, design: .monospaced) }
    #else
    /// 14 pt: rows, values, sidebar items.
    static var kitBody: Font { .system(size: 14) }
    /// 14 pt semibold: column titles.
    static var kitTitle: Font { .system(size: 14, weight: .semibold) }
    /// 17 pt semibold: the item title in a detail view.
    static var kitHeading: Font { .system(size: 17, weight: .semibold) }
    /// 13 pt: field labels, group titles, search.
    static var kitLabel: Font { .system(size: 13) }
    /// 13 pt medium: text in buttons.
    static var kitButton: Font { .system(size: 13, weight: .medium) }
    /// 12 pt: details, counts, footers.
    static var kitDetail: Font { .system(size: 12) }
    /// 12 pt semibold: section labels in sidebars and lists.
    static var kitSection: Font { .system(size: 12, weight: .semibold) }
    /// 13.5 pt monospaced: secrets, keys, codes.
    static var kitMono: Font { .system(size: 13.5, design: .monospaced) }
    #endif
}
