import Foundation

enum ReminderDecision: Equatable {
    case notify
    case deferReminder(reason: String, deferMinutes: Double)
    case waitUntilUserReturns(reason: String, checkAgainInMinutes: Double)
}

struct ReminderPolicy {
    func evaluate(
        snapshot: SystemSnapshot,
        settings: AppSettings,
        totalDeferredMinutes: Double
    ) -> ReminderDecision {
        if snapshot.idleSeconds >= settings.awayIdleThresholdSeconds {
            return .waitUntilUserReturns(reason: "你暂时不在电脑前", checkAgainInMinutes: 5)
        }

        guard totalDeferredMinutes < settings.maxDeferMinutes else {
            return .notify
        }

        if let bundleID = snapshot.frontmostBundleID {
            if settings.meetingAppBundleIDs.contains(bundleID), snapshot.idleSeconds <= settings.busyIdleThresholdSeconds {
                return .deferReminder(reason: "当前像是在开会", deferMinutes: settings.deferMinutes)
            }

            if settings.codingAppBundleIDs.contains(bundleID), snapshot.idleSeconds <= settings.busyIdleThresholdSeconds {
                return .deferReminder(reason: "当前像是在专注编码", deferMinutes: settings.deferMinutes)
            }
        }

        return .notify
    }
}
