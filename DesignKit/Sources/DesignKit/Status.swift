import SwiftUI

/// The state of a step, a check or a job as a small mark: Heroicons for ok, warning, error and
/// pending, and a turning arc for working. Only warning (yellow) and error (red) take a colour.
/// A new state morphs in like the copy check.
public struct KitStatusIcon: View {
    public enum Status: Sendable { case ok, warning, error, pending, working }
    let status: Status
    let size: CGFloat
    let label: String?

    public init(_ status: Status, size: CGFloat = 18, label: String? = nil) {
        self.status = status
        self.size = size
        self.label = label
    }

    public var body: some View {
        ZStack {
            KitStatusMark(status: status, size: size).id(status).transition(.kitMorph)
        }
        .frame(width: size, height: size)
        .animation(Kit.Motion.base, value: status)
        .accessibilityElement()
        .accessibilityLabel(label ?? defaultLabel)
    }

    private var defaultLabel: String {
        switch status {
        case .ok: "Done"
        case .warning: "Warning"
        case .error: "Error"
        case .pending: "Pending"
        case .working: "Working"
        }
    }
}

private struct KitStatusMark: View {
    let status: KitStatusIcon.Status
    let size: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        switch status {
        // Heroicons; only "working" is drawn, as it turns.
        case .ok: KitIconImage(.done, size: size).foregroundStyle(.primary)
        case .warning: KitIconImage(.alert, size: size).foregroundStyle(Color.kitWarningIcon)
        case .error: KitIconImage(.clear, size: size).foregroundStyle(Color.kitErrorText)
        case .pending: KitIconImage(.clock, size: size).foregroundStyle(.tertiary)
        case .working:
            let width = max(1.5, size * 0.1)
            ZStack {
                Circle().strokeBorder(Color.kitTile, lineWidth: width)
                KitTurningArc(width: width, color: Color.primary.resolve(in: environment).cgColor, turning: !reduceMotion)
            }
        }
    }

    @Environment(\.self) private var environment
}

/// The working arc, turned by Core Animation in the render server: SwiftUI does no work per
/// frame, so a spinner costs next to no CPU, and none while its window is hidden. A TimelineView
/// here relaid out its whole window every frame: about 40 % CPU.
private struct KitTurningArc {
    let width: CGFloat
    let color: CGColor
    let turning: Bool

    @MainActor func update(_ view: KitArcView) {
        view.arc.lineWidth = width
        view.arc.strokeColor = color
        view.turning = turning
    }
}

#if canImport(AppKit)
import AppKit

extension KitTurningArc: NSViewRepresentable {
    func makeNSView(context: Context) -> KitArcView { KitArcView() }
    func updateNSView(_ view: KitArcView, context: Context) { update(view) }
}

final class KitArcView: NSView {
    let arc = CAShapeLayer()
    var turning = true { didSet { turn() } }

    init() {
        super.init(frame: .zero)
        wantsLayer = true
        arc.fillColor = nil
        arc.lineCap = .round
        arc.strokeEnd = 0.28
        layer?.addSublayer(arc)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func layout() {
        super.layout()
        place(arc, in: bounds)
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        turn()
    }

    /// AppKit's y axis points up: a negative turn runs clockwise, as SwiftUI's did.
    private func turn() { spin(arc, on: turning && window != nil, by: -2 * .pi) }
}
#else
import UIKit

extension KitTurningArc: UIViewRepresentable {
    func makeUIView(context: Context) -> KitArcView { KitArcView() }
    func updateUIView(_ view: KitArcView, context: Context) { update(view) }
}

final class KitArcView: UIView {
    let arc = CAShapeLayer()
    var turning = true { didSet { turn() } }

    init() {
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        arc.fillColor = nil
        arc.lineCap = .round
        arc.strokeEnd = 0.28
        layer.addSublayer(arc)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func layoutSubviews() {
        super.layoutSubviews()
        place(arc, in: bounds)
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        turn()
    }

    private func turn() { spin(arc, on: turning && window != nil, by: 2 * .pi) }
}
#endif

/// The arc fills `bounds`, its stroke inside the edge, as `Circle().inset(by: width / 2)`.
@MainActor private func place(_ arc: CAShapeLayer, in bounds: CGRect) {
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    arc.frame = bounds
    let inset = arc.lineWidth / 2
    arc.path = CGPath(ellipseIn: bounds.insetBy(dx: inset, dy: inset), transform: nil)
    CATransaction.commit()
}

/// One turn every 0.9 s while `on`; off, the arc stands still at its start.
@MainActor private func spin(_ arc: CAShapeLayer, on: Bool, by angle: CGFloat) {
    let key = "kitTurn"
    guard on else { arc.removeAnimation(forKey: key); return }
    guard arc.animation(forKey: key) == nil else { return }
    let turn = CABasicAnimation(keyPath: "transform.rotation.z")
    turn.fromValue = 0
    turn.toValue = angle
    turn.duration = 0.9
    turn.repeatCount = .infinity
    turn.isRemovedOnCompletion = false
    arc.add(turn, forKey: key)
}

/// A thin bar for work in progress: it fills from the left when `value` (0–1) is known, and a short
/// segment sweeps across it when it is not. With Reduce Motion the sweep stands still.
public struct KitProgressBar: View {
    @Environment(\.kitTheme) private var theme
    let value: Double?
    let label: String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(value: Double? = nil, label: String = "Progress") {
        self.value = value
        self.label = label
    }

    public var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            if let value {
                Rectangle().fill(theme.accent)
                    .scaleEffect(x: min(1, max(0, value)), anchor: .leading)
                    .animation(Kit.Motion.base, value: value)
            } else {
                // The segment is 40 % wide and runs from just before the start to just past the end.
                TimelineView(.animation(paused: reduceMotion)) { context in
                    let phase = context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1.4) / 1.4
                    Capsule().fill(theme.accent)
                        .frame(width: width * 0.4)
                        .offset(x: width * 0.4 * (reduceMotion ? 0.75 : phase * 3.5 - 1))
                }
            }
        }
        .frame(height: 4)
        .background(Color.kitTile)
        .clipShape(Capsule())
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityValue(value.map { "\(Int((min(1, max(0, $0)) * 100).rounded())) percent" } ?? "In progress")
    }
}

/// One glyph making way for another, as the copy icon becomes a check: it shrinks to half,
/// blurs 2 pt and fades, so the two never show a hard seam.
struct KitMorphEffect: ViewModifier {
    let hidden: Bool

    func body(content: Content) -> some View {
        content
            .opacity(hidden ? 0 : 1)
            .scaleEffect(hidden ? 0.5 : 1)
            .blur(radius: hidden ? 2 : 0)
    }
}

extension AnyTransition {
    static var kitMorph: AnyTransition {
        .modifier(active: KitMorphEffect(hidden: true), identity: KitMorphEffect(hidden: false))
    }
}
