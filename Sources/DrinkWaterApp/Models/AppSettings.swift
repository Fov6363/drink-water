import Foundation

struct AppSettings: Codable, Equatable {
    var reminderIntervalMinutes: Double = 30
    var deferMinutes: Double = 10
    var maxDeferMinutes: Double = 60
    var busyIdleThresholdSeconds: Double = 120
    var awayIdleThresholdSeconds: Double = 300
    var codingAppsText: String = "com.apple.dt.Xcode, com.microsoft.VSCode, com.todesktop.230313mzl4w4u92, com.googlecode.iterm2, com.apple.Terminal"
    var meetingAppsText: String = "us.zoom.xos, com.microsoft.teams2, com.tinyspeck.slackmacgap"

    var codingAppBundleIDs: Set<String> {
        parseBundleIDs(from: codingAppsText)
    }

    var meetingAppBundleIDs: Set<String> {
        parseBundleIDs(from: meetingAppsText)
    }

    private func parseBundleIDs(from value: String) -> Set<String> {
        Set(
            value
                .split(separator: ",")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        )
    }
}

extension UserDefaults {
    private static let settingsKey = "drink-water.settings"

    func loadSettings() -> AppSettings {
        guard let data = data(forKey: Self.settingsKey) else {
            return AppSettings()
        }

        return (try? JSONDecoder().decode(AppSettings.self, from: data)) ?? AppSettings()
    }

    func saveSettings(_ settings: AppSettings) {
        guard let data = try? JSONEncoder().encode(settings) else {
            return
        }

        set(data, forKey: Self.settingsKey)
    }
}
