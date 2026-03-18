import AppKit
import Foundation

protocol SystemSignalProviding {
    func captureSnapshot(now: Date) -> SystemSnapshot
}

struct SystemSignalService: SystemSignalProviding {
    func captureSnapshot(now: Date = .now) -> SystemSnapshot {
        let app = NSWorkspace.shared.frontmostApplication

        return SystemSnapshot(
            capturedAt: now,
            frontmostAppName: app?.localizedName ?? "Unknown",
            frontmostBundleID: app?.bundleIdentifier,
            idleSeconds: currentIdleSeconds()
        )
    }

    private func currentIdleSeconds() -> Double {
        let eventTypes: [CGEventType] = [.keyDown, .mouseMoved, .leftMouseDown, .rightMouseDown, .scrollWheel]

        return eventTypes
            .map { CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: $0) }
            .min() ?? 0
    }
}
