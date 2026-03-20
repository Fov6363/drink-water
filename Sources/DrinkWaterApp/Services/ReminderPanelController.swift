import AppKit
import SwiftUI

@MainActor
final class ReminderPanelController {
    private var panel: NSPanel?

    func show(message: String, actionTitle: String, drinkStats: DrinkStats, onConfirm: @escaping () -> Void) {
        if panel == nil {
            panel = makePanel()
        }

        guard let panel else { return }

        let rootView = ReminderPanelView(message: message, actionTitle: actionTitle, drinkStats: drinkStats, onConfirm: { [weak self] in
            onConfirm()
            self?.dismiss()
        }, onDismiss: { [weak self] in
            self?.dismiss()
        })

        panel.contentView = NSHostingView(rootView: rootView)
        position(panel: panel)
        panel.orderFrontRegardless()
        NSApp.activate(ignoringOtherApps: false)
    }

    func dismiss() {
        panel?.orderOut(nil)
    }

    private func makePanel() -> NSPanel {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 320, height: 180),
            styleMask: [.nonactivatingPanel, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        panel.level = .floating
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isMovableByWindowBackground = true
        return panel
    }

    private func position(panel: NSPanel) {
        guard let screen = NSScreen.main ?? NSScreen.screens.first else {
            return
        }

        let visibleFrame = screen.visibleFrame
        let x = visibleFrame.maxX - panel.frame.width - 24
        let y = visibleFrame.minY + 24
        panel.setFrameOrigin(NSPoint(x: x, y: y))
    }
}
