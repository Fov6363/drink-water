import SwiftUI

struct SettingsView: View {
    @Bindable var controller: ReminderController

    var body: some View {
        Form {
            Text("提醒规则")
                .font(.headline)

            Stepper(value: $controller.settings.reminderIntervalMinutes, in: 15...120, step: 5) {
                row(title: "基础提醒间隔", value: "\(Int(controller.settings.reminderIntervalMinutes)) 分钟")
            }

            Stepper(value: $controller.settings.deferMinutes, in: 5...30, step: 5) {
                row(title: "忙碌时延后", value: "\(Int(controller.settings.deferMinutes)) 分钟")
            }

            Stepper(value: $controller.settings.maxDeferMinutes, in: 15...180, step: 15) {
                row(title: "最长累计延后", value: "\(Int(controller.settings.maxDeferMinutes)) 分钟")
            }

            Divider()

            Text("活跃度阈值")
                .font(.headline)

            Stepper(value: $controller.settings.busyIdleThresholdSeconds, in: 30...300, step: 15) {
                row(title: "忙碌判定", value: "\(Int(controller.settings.busyIdleThresholdSeconds)) 秒内有操作")
            }

            Stepper(value: $controller.settings.awayIdleThresholdSeconds, in: 120...1800, step: 60) {
                row(title: "离开电脑判定", value: "\(Int(controller.settings.awayIdleThresholdSeconds)) 秒无操作")
            }

            Divider()

            Text("应用列表")
                .font(.headline)

            VStack(alignment: .leading, spacing: 6) {
                Text("编码应用 Bundle ID，用逗号分隔")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("", text: $controller.settings.codingAppsText, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3...5)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("会议应用 Bundle ID，用逗号分隔")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("", text: $controller.settings.meetingAppsText, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3...5)
            }
        }
        .formStyle(.grouped)
    }

    @ViewBuilder
    private func row(title: String, value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
        }
    }
}
