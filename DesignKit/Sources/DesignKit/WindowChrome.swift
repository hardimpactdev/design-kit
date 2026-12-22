#if os(macOS)
import SwiftUI
import AppKit

/// Puts the window controls at `Kit.trafficLights`, centred in the first bar instead of the
/// system's 28 pt title bar, and hands over the hosting window.
/// Use it on a window with `.windowStyle(.hiddenTitleBar)`.
public struct KitWindowChrome: NSViewRepresentable {
    let trafficLights: CGPoint
    let onWindow: (NSWindow) -> Void

    public init(trafficLights: CGPoint = Kit.trafficLights, onWindow: @escaping (NSWindow) -> Void = { _ in }) {
        self.trafficLights = trafficLights
        self.onWindow = onWindow
    }

    public func makeCoordinator() -> Coordinator { Coordinator() }

    public func makeNSView(context: Context) -> NSView {
        let view = HookView()
        let coordinator = context.coordinator
        let point = trafficLights
        let onWindow = onWindow
        view.onWindow = { window in coordinator.attach(window, trafficLights: point, onWindow: onWindow) }
        view.onLayout = { coordinator.layout() }
        return view
    }

    public func updateNSView(_ view: NSView, context: Context) {}

    /// AppKit lays the title bar out again after resizes and appearance changes; each time,
    /// the buttons go back to their system place. The hook puts them back.
    final class HookView: NSView {
        var onWindow: ((NSWindow) -> Void)?
        var onLayout: (() -> Void)?
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if let window { onWindow?(window) }
        }
        override func viewDidChangeEffectiveAppearance() {
            super.viewDidChangeEffectiveAppearance()
            DispatchQueue.main.async { [weak self] in self?.onLayout?() }
        }
        override func layout() {
            super.layout()
            DispatchQueue.main.async { [weak self] in self?.onLayout?() }
        }
    }

    @MainActor public final class Coordinator {
        private weak var window: NSWindow?
        private var point = CGPoint.zero
        private var observers: [NSObjectProtocol] = []

        func attach(_ window: NSWindow, trafficLights: CGPoint, onWindow: (NSWindow) -> Void) {
            guard self.window !== window else { return }
            self.window = window
            point = trafficLights
            observers.forEach(NotificationCenter.default.removeObserver)
            observers = [NSWindow.didResizeNotification, NSWindow.didEndLiveResizeNotification,
                         NSWindow.didExitFullScreenNotification, NSWindow.didBecomeKeyNotification,
                         NSWindow.didResignKeyNotification].map { name in
                NotificationCenter.default.addObserver(forName: name, object: window, queue: .main) { [weak self] _ in
                    MainActor.assumeIsolated { self?.layout() }
                }
            }
            onWindow(window)
            layout()
        }

        func layout() {
            guard let window else { return }
            KitWindowChrome.placeTrafficLights(in: window, at: point)
        }
    }

    /// Moves the close, minimise and zoom buttons. `point.x` is the close button's left edge,
    /// `point.y` the buttons' vertical centre, both from the window's top left.
    public static func placeTrafficLights(in window: NSWindow, at point: CGPoint) {
        guard !window.styleMask.contains(.fullScreen),
              let close = window.standardWindowButton(.closeButton),
              let minimize = window.standardWindowButton(.miniaturizeButton),
              let zoom = window.standardWindowButton(.zoomButton),
              let container = close.superview?.superview else { return }
        var frame = container.frame
        frame.size.height = point.y * 2
        frame.origin.y = window.frame.height - frame.height
        container.frame = frame
        let spacing = minimize.frame.minX - close.frame.minX
        for (index, button) in [close, minimize, zoom].enumerated() {
            guard let superview = button.superview else { continue }
            let center = superview.convert(NSPoint(x: 0, y: window.frame.height - point.y), from: nil)
            button.setFrameOrigin(NSPoint(x: point.x + CGFloat(index) * spacing, y: center.y - button.frame.height / 2))
        }
    }
}
#endif
