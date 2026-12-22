import SwiftUI

/// Equal-width, one-click choices inside a `KitToolbarGroup`. The group supplies Liquid Glass;
/// a translucent raised capsule slides beneath the selected label. Use `KitSegmented` in forms.
public struct KitGlassSegmented<Value: Hashable>: View {
    @Binding private var selection: Value
    private let options: [(value: Value, title: String)]
    @State private var hovered: Int?
    @Environment(\.kitToolbarHeight) private var height
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(selection: Binding<Value>, options: [(value: Value, title: String)]) {
        _selection = selection
        self.options = options
    }

    private var index: Int? { options.firstIndex { $0.value == selection } }

    public var body: some View {
        KitEqualWidths(spacing: 2) {
            ForEach(options.indices, id: \.self) { index in
                let option = options[index]
                let chosen = index == self.index
                Button { selection = option.value } label: {
                    Text(option.title)
                        .font(.kitButton)
                        .lineLimit(1)
                        .padding(.horizontal, 11)
                        .frame(maxWidth: .infinity)
                        .frame(height: height - 4)
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .foregroundStyle(chosen || hovered == index ? HierarchicalShapeStyle.primary : .secondary)
                .background(hovered == index && !chosen ? Color.kitHover : .clear, in: Capsule())
                .onHover { hovered = $0 ? index : (hovered == index ? nil : hovered) }
                .accessibilityAddTraits(chosen ? .isSelected : [])
            }
        }
        .background {
            if let index {
                GeometryReader { geometry in
                    let count = CGFloat(options.count)
                    let width = (geometry.size.width - 2 * (count - 1)) / count
                    Capsule()
                        .fill(Color.kitRaised.opacity(0.8))
                        .overlay(Capsule().fill(Color.kitDynamic(
                            light: 0xFFFFFF, lightAlpha: 0, dark: 0xFFFFFF, darkAlpha: 0.08)))
                        .overlay(Capsule().strokeBorder(Color.kitSeparator, lineWidth: 0.5))
                        .shadow(color: Color.kitRaisedShadow, radius: 1, y: 0.5)
                        .frame(width: width)
                        .offset(x: CGFloat(index) * (width + 2))
                }
                .allowsHitTesting(false)
            }
        }
        .animation(reduceMotion ? nil : Kit.Motion.base, value: index)
        .accessibilityElement(children: .contain)
    }
}
