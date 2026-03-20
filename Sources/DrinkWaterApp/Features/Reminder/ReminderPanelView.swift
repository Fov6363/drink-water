import SwiftUI

struct ReminderPanelView: View {
    let message: String
    let actionTitle: String
    let drinkStats: DrinkStats
    let onConfirm: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("喝水提醒", systemImage: "drop.circle.fill")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.blue)

            Text(message)
                .font(.body)
                .foregroundStyle(.primary)

            Text("今天已喝水 \(drinkStats.totalDrinkCount) 杯")
                .font(.body)
                .foregroundStyle(.secondary)
            Text("上次喝水 \(drinkStats.lastDrinkAt?.formatted(date: .omitted, time: .shortened) ?? "无")")
                .font(.body)
                .foregroundStyle(.secondary)

            HStack {
                Button("稍后") {
                    onDismiss()
                }

                Spacer()

                Button(actionTitle) {
                    onConfirm()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(20)
        .frame(width: 320)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.ultraThickMaterial)
                .shadow(color: .black.opacity(0.16), radius: 20, y: 8)
        )
        .padding(8)
    }
}
