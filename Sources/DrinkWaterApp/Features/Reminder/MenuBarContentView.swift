import SwiftUI

struct MenuBarContentView: View {
    @Bindable var controller: ReminderController

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Drink Water")
                .font(.headline)

            statusRow(title: "下次提醒", value: controller.nextReminderDate.formatted(date: .omitted, time: .shortened))
            statusRow(title: "当前状态", value: controller.lastDecisionDescription)

            if let lastWaterAt = controller.lastWaterAt {
                statusRow(title: "上次喝水", value: lastWaterAt.formatted(date: .omitted, time: .shortened))
            }

            Divider()


            Button("立即提醒") {
                controller.remindNow()
            }

            Button("我刚喝过水") {
                controller.markDrankWater()
            }

            Button("跳过这次") {
                controller.skipOnce()
            }

            Divider()

            SettingsLink {
                Text("设置")
            }

            Button("退出") {
                NSApp.terminate(nil)
            }
        }
        .padding(14)
    }

    @ViewBuilder
    private func statusRow(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
