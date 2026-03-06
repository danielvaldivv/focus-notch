import AppKit
import SwiftUI

private class NotchPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect {
        return frameRect
    }
}

@Observable
class NotchWindowManager {
    var isExpanded = false

    private var panel: NotchPanel?
    private var globalMonitor: Any?
    private var localMonitor: Any?
    private var collapseTimer: Timer?

    private let expandedWidth: CGFloat = 340
    private let expandedHeight: CGFloat = 420
    private var currentScreen: NSScreen?

    private var targetScreen: NSScreen {
        NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? NSScreen.main ?? NSScreen.screens[0]
    }

    private func notchHeightFor(_ screen: NSScreen) -> CGFloat {
        let inset = screen.safeAreaInsets.top
        return inset > 0 ? inset : screen.frame.maxY - screen.visibleFrame.maxY
    }

    func setupPanel(store: TaskStore) {
        let screen = targetScreen
        let triggerHeight = notchHeightFor(screen)

        let panelRect = NSRect(
            x: screen.frame.midX - expandedWidth / 2,
            y: screen.frame.maxY - triggerHeight,
            width: expandedWidth,
            height: triggerHeight
        )

        let panel = NotchPanel(
            contentRect: panelRect,
            styleMask: [.borderless, .nonactivatingPanel, .hudWindow],
            backing: .buffered,
            defer: false
        )

        panel.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.screenSaverWindow)))
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        panel.isMovable = false
        panel.hidesOnDeactivate = false
        panel.acceptsMouseMovedEvents = true
        panel.isFloatingPanel = true

        let rootView = NotchContentView(store: store, windowManager: self)
        let hostingView = NSHostingView(rootView: rootView)
        panel.contentView = hostingView
        panel.orderFrontRegardless()
        panel.setFrame(panelRect, display: true)

        self.panel = panel
        startMouseTracking()
    }

    // MARK: - Mouse Tracking

    private func startMouseTracking() {
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved) { [weak self] event in
            self?.handleMouseMoved()
        }
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .mouseMoved) { [weak self] event in
            self?.handleMouseMoved()
            return event
        }
    }

    private func handleMouseMoved() {
        let mouseLocation = NSEvent.mouseLocation
        let mouseScreen = NSScreen.screens.first(where: { $0.frame.contains(mouseLocation) }) ?? targetScreen
        let triggerHeight = notchHeightFor(mouseScreen)

        let notchZone = NSRect(
            x: mouseScreen.frame.midX - expandedWidth / 2,
            y: mouseScreen.frame.maxY - triggerHeight,
            width: expandedWidth,
            height: triggerHeight
        )

        let activeScreen = currentScreen ?? mouseScreen
        let expandedZone = NSRect(
            x: activeScreen.frame.midX - expandedWidth / 2,
            y: activeScreen.frame.maxY - expandedHeight,
            width: expandedWidth,
            height: expandedHeight
        )

        if !isExpanded && notchZone.contains(mouseLocation) {
            collapseTimer?.invalidate()
            collapseTimer = nil
            expand(on: mouseScreen)
        } else if isExpanded && !expandedZone.contains(mouseLocation) {
            scheduleCollapse()
        } else if isExpanded && expandedZone.contains(mouseLocation) {
            collapseTimer?.invalidate()
            collapseTimer = nil
        }
    }

    // MARK: - Expand / Collapse

    func toggle() {
        if isExpanded {
            collapseTimer?.invalidate()
            collapseTimer = nil
            collapse()
        } else {
            let mouseLocation = NSEvent.mouseLocation
            let screen = NSScreen.screens.first(where: { $0.frame.contains(mouseLocation) }) ?? targetScreen
            expand(on: screen)
        }
    }

    func showWelcome() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            guard let self else { return }
            self.expand(on: self.targetScreen)
            // Closes naturally: when mouse leaves the expanded zone,
            // handleMouseMoved() fires scheduleCollapse() → 0.4s → collapse()
        }
    }

    func expand(on screen: NSScreen) {
        guard !isExpanded, let panel else { return }
        currentScreen = screen
        isExpanded = true
        panel.hasShadow = true
        panel.makeKey()

        let triggerHeight = notchHeightFor(screen)
        panel.setFrame(
            NSRect(x: screen.frame.midX - expandedWidth / 2,
                   y: screen.frame.maxY - triggerHeight,
                   width: expandedWidth, height: triggerHeight),
            display: false
        )

        let expandedX = screen.frame.midX - expandedWidth / 2
        let bounceAmount: CGFloat = 14

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.32
            context.timingFunction = CAMediaTimingFunction(controlPoints: 0.16, 1.0, 0.3, 1.0)
            panel.animator().setFrame(
                NSRect(x: expandedX,
                       y: screen.frame.maxY - expandedHeight - bounceAmount,
                       width: expandedWidth,
                       height: expandedHeight + bounceAmount),
                display: true
            )
        } completionHandler: { [weak panel, weak self] in
            guard let panel, let self else { return }
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.18
                context.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                panel.animator().setFrame(
                    NSRect(x: expandedX,
                           y: screen.frame.maxY - self.expandedHeight,
                           width: self.expandedWidth,
                           height: self.expandedHeight),
                    display: true
                )
            }
        }
    }

    func collapse() {
        guard isExpanded, let panel else { return }
        let activeScreen = currentScreen ?? targetScreen
        let triggerHeight = notchHeightFor(activeScreen)
        let collapseX = activeScreen.frame.midX - expandedWidth / 2
        let bounceAmount: CGFloat = 10
        isExpanded = false

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.18
            context.timingFunction = CAMediaTimingFunction(controlPoints: 0.55, 0, 1.0, 0.45)
            panel.animator().setFrame(
                NSRect(x: collapseX,
                       y: activeScreen.frame.maxY - triggerHeight - bounceAmount,
                       width: expandedWidth,
                       height: triggerHeight + bounceAmount),
                display: true
            )
        } completionHandler: { [weak panel, weak self] in
            guard let panel, let self else { return }
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.12
                context.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                panel.animator().setFrame(
                    NSRect(x: collapseX,
                           y: activeScreen.frame.maxY - triggerHeight,
                           width: self.expandedWidth,
                           height: triggerHeight),
                    display: true
                )
            } completionHandler: { [weak self] in
                guard let self else { return }
                self.panel?.hasShadow = false
                self.currentScreen = nil
                let home = self.targetScreen
                let homeHeight = self.notchHeightFor(home)
                self.panel?.setFrame(
                    NSRect(x: home.frame.midX - self.expandedWidth / 2,
                           y: home.frame.maxY - homeHeight,
                           width: self.expandedWidth, height: homeHeight),
                    display: false
                )
            }
        }
    }

    private func scheduleCollapse() {
        collapseTimer?.invalidate()
        collapseTimer = Timer.scheduledTimer(withTimeInterval: Preferences.collapseDelay, repeats: false) { [weak self] _ in
            self?.collapse()
        }
    }

    deinit {
        if let globalMonitor { NSEvent.removeMonitor(globalMonitor) }
        if let localMonitor { NSEvent.removeMonitor(localMonitor) }
        collapseTimer?.invalidate()
    }
}
