import Foundation
import Observation
import SwiftUI

@Observable
@MainActor
final class ReminderController {
    var settings: AppSettings {
        didSet {
            defaults.saveSettings(settings)
            resetSchedule(startingAt: .now)
        }
    }

    var nextReminderDate: Date
    var lastDecisionDescription = "等待下一次提醒"
    var lastWaterAt: Date?
    var drinkStats: DrinkStats {
        didSet {
            defaults.saveDrinkStats(drinkStats)
        }
    }

    private let defaults: UserDefaults
    private let signalProvider: SystemSignalProviding
    private let policy = ReminderPolicy()
    private let panelController = ReminderPanelController()
    private var timer: Timer?
    private var totalDeferredMinutes = 0.0

    init(
        defaults: UserDefaults = .standard,
        signalProvider: SystemSignalProviding = SystemSignalService()
    ) {
        self.defaults = defaults
        self.signalProvider = signalProvider
        let savedSettings = defaults.loadSettings()
        settings = savedSettings
        nextReminderDate = .now.addingTimeInterval(savedSettings.reminderIntervalMinutes * 60)
        drinkStats = defaults.loadDrinkStats()
        start()
    }

    var menuBarIconName: String {
        guard let lastWaterAt else {
            return "drop"
        }

        return Date.now.timeIntervalSince(lastWaterAt) > settings.reminderIntervalMinutes * 60 ? "drop.triangle" : "drop.fill"
    }

    func start() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick(now: .now)
            }
        }
        timer?.tolerance = 3
    }

    func tick(now: Date) {
        guard now >= nextReminderDate else {
            return
        }

        let snapshot = signalProvider.captureSnapshot(now: now)
        let decision = policy.evaluate(
            snapshot: snapshot,
            settings: settings,
            totalDeferredMinutes: totalDeferredMinutes
        )

        switch decision {
        case .notify:
            totalDeferredMinutes = 0
            lastDecisionDescription = "提醒已弹出"
            panelController.show(
                message: buildReminderMessage(from: snapshot),
                actionTitle: "已喝水",
                drinkStats: drinkStats,
            ) { [weak self] in
                self?.drinkStats.increment()
                self?.markDrankWater(now: .now)
            }
            nextReminderDate = now.addingTimeInterval(settings.reminderIntervalMinutes * 60)
        case let .deferReminder(reason, deferMinutes):
            totalDeferredMinutes += deferMinutes
            lastDecisionDescription = "\(reason)，延后 \(Int(deferMinutes)) 分钟"
            nextReminderDate = now.addingTimeInterval(deferMinutes * 60)
        case let .waitUntilUserReturns(reason, checkAgainInMinutes):
            lastDecisionDescription = "\(reason)，\(Int(checkAgainInMinutes)) 分钟后再看"
            nextReminderDate = now.addingTimeInterval(checkAgainInMinutes * 60)
        }
    }

    func remindNow() {
        totalDeferredMinutes = 0
        tick(now: nextReminderDate)
    }

    func skipOnce() {
        totalDeferredMinutes += settings.deferMinutes
        lastDecisionDescription = "手动跳过一次，延后 \(Int(settings.deferMinutes)) 分钟"
        nextReminderDate = .now.addingTimeInterval(settings.deferMinutes * 60)
        panelController.dismiss()
    }

    func markDrankWater(now: Date = .now) {
        lastWaterAt = now
        lastDecisionDescription = "已记录喝水时间"
        totalDeferredMinutes = 0
        nextReminderDate = now.addingTimeInterval(settings.reminderIntervalMinutes * 60)
    }

    func resetSchedule(startingAt now: Date) {
        totalDeferredMinutes = 0
        nextReminderDate = now.addingTimeInterval(settings.reminderIntervalMinutes * 60)
        lastDecisionDescription = "提醒计划已更新"
    }

    private func buildReminderMessage(from snapshot: SystemSnapshot) -> String {
        if let bundleID = snapshot.frontmostBundleID {
            return "该喝水了。\n当前应用：\(snapshot.frontmostAppName)\n\(bundleID)"
        }

        return "该喝水了。\n当前应用：\(snapshot.frontmostAppName)"
    }
}
