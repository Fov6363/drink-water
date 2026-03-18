import Foundation
import Testing
@testable import DrinkWaterApp

struct ReminderPolicyTests {
    private let policy = ReminderPolicy()
    private let settings = AppSettings()

    @Test
    func codingAppWithRecentActivityShouldDefer() {
        let snapshot = SystemSnapshot(
            capturedAt: .now,
            frontmostAppName: "Xcode",
            frontmostBundleID: "com.apple.dt.Xcode",
            idleSeconds: 30
        )

        let decision = policy.evaluate(snapshot: snapshot, settings: settings, totalDeferredMinutes: 0)

        #expect(decision == .deferReminder(reason: "当前像是在专注编码", deferMinutes: settings.deferMinutes))
    }

    @Test
    func meetingAppWithRecentActivityShouldDefer() {
        let snapshot = SystemSnapshot(
            capturedAt: .now,
            frontmostAppName: "Zoom",
            frontmostBundleID: "us.zoom.xos",
            idleSeconds: 20
        )

        let decision = policy.evaluate(snapshot: snapshot, settings: settings, totalDeferredMinutes: 0)

        #expect(decision == .deferReminder(reason: "当前像是在开会", deferMinutes: settings.deferMinutes))
    }

    @Test
    func awayFromKeyboardShouldWaitUntilReturn() {
        let snapshot = SystemSnapshot(
            capturedAt: .now,
            frontmostAppName: "Finder",
            frontmostBundleID: "com.apple.finder",
            idleSeconds: 800
        )

        let decision = policy.evaluate(snapshot: snapshot, settings: settings, totalDeferredMinutes: 0)

        #expect(decision == .waitUntilUserReturns(reason: "你暂时不在电脑前", checkAgainInMinutes: 5))
    }

    @Test
    func maxDeferredReachedShouldNotify() {
        let snapshot = SystemSnapshot(
            capturedAt: .now,
            frontmostAppName: "Xcode",
            frontmostBundleID: "com.apple.dt.Xcode",
            idleSeconds: 10
        )

        let decision = policy.evaluate(
            snapshot: snapshot,
            settings: settings,
            totalDeferredMinutes: settings.maxDeferMinutes
        )

        #expect(decision == .notify)
    }
}
