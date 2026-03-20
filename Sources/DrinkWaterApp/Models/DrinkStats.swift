import Foundation

struct DrinkStats: Codable, Equatable {
    var totalDrinkCount: Int = 0
    var countDate: Date?
    var lastDrinkAt: Date?



    mutating func increment() {
        if countDate == nil {
            countDate = Date()
        }
        if !Calendar.current.isDateInToday(countDate!) {
            countDate = Date()
            totalDrinkCount = 0
        }

        totalDrinkCount += 1
        lastDrinkAt = Date()
    }
}

extension UserDefaults {
    private static let drinkStatsKey = "drink-water.drink-stats"

    func loadDrinkStats() -> DrinkStats {
        guard let data = data(forKey: Self.drinkStatsKey) else {
            return DrinkStats()
        }

        return (try? JSONDecoder().decode(DrinkStats.self, from: data)) ?? DrinkStats()
    }

    func saveDrinkStats(_ stats: DrinkStats) {
        guard let data = try? JSONEncoder().encode(stats) else {
            return
        }

        set(data, forKey: Self.drinkStatsKey)
    }

}
