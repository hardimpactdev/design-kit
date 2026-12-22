import SwiftUI

/// Stable pages behind a glass tab picker. Every page keeps its view identity, scroll position,
/// and prepared content when selection changes. Supply a small, fixed set of page identifiers.
/// The picker stays outside the container so its native glass animation is preserved.
public struct KitTabPages<ID: Hashable, Page: View>: View {
    private let pages: [ID]
    private let selection: ID
    private let page: (ID) -> Page
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(_ pages: [ID], selection: ID, @ViewBuilder page: @escaping (ID) -> Page) {
        self.pages = pages
        self.selection = selection
        self.page = page
    }

    public var body: some View {
        ZStack {
            ForEach(pages, id: \.self) { id in
                page(id)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .opacity(id == selection ? 1 : 0)
                    .allowsHitTesting(id == selection)
                    .accessibilityHidden(id != selection)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: selection)
    }
}
