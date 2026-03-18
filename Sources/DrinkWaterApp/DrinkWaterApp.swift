import SwiftUI

@main
struct DrinkWaterApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var reminderController = ReminderController()

    var body: some Scene {
        MenuBarExtra("Drink Water", systemImage: reminderController.menuBarIconName) {
            MenuBarContentView(controller: reminderController)
                .frame(width: 280)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView(controller: reminderController)
                .frame(width: 420)
                .padding(20)
        }
    }
}
