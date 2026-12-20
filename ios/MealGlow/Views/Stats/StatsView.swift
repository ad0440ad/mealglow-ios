import SwiftUI
import Charts

private struct DailyCaloriePoint: Identifiable {
    let id: String
    let label: String
    let kcal: Double
    let isOver: Bool
}

struct StatsView: View {
    @Environment(\.mealGlowPalette) private var palette
    @Bindable var vm: DietTrackerViewModel
    @State private var rangeDays: Int = 7

    private var points: [DailyCaloriePoint] {
        let cal = Calendar.current
        let today = Date()
        return (0..<rangeDays).reversed().compactMap { offset in
            guard let date = cal.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let key = DateKeyFormatter.string(from: date)
            let dayTotal = vm.meals
                .filter { $0.dateKey == key }
                .reduce(0.0) { $0 + $1.nutrition.caloriesKcal }
            let comp = cal.dateComponents([.month, .day], from: date)
            let label = "\(comp.month ?? 1)/\(comp.day ?? 1)"
            return DailyCaloriePoint(id: key, label: label, kcal: dayTotal, isOver: dayTotal > vm.goals.caloriesKcal)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Picker("區間", selection: $rangeDays) {
                    Text("近 7 日").tag(7)
                    Text("近 14 日").tag(14)
                }
                .pickerStyle(.segmented)

                VStack(alignment: .leading, spacing: 12) {
                    Text("每日熱量長條圖")
                        .font(.headline)

                    Chart {
                        ForEach(points) { pt in
                            BarMark(
                                x: .value("日期", pt.label),
                                y: .value("熱量", pt.kcal)
                            )
                            .foregroundStyle(pt.isOver ? MealGlowPalette.calorieOver : MealGlowPalette.calorieOk)
                            .cornerRadius(6)
                        }
                        RuleMark(y: .value("目標", vm.goals.caloriesKcal))
                            .lineStyle(StrokeStyle(lineWidth: 2, dash: [6, 4]))
                            .foregroundStyle(palette.secondary)
                    }
                    .frame(height: 240)
                }
                .padding(18)
                .background(palette.surface, in: RoundedRectangle(cornerRadius: 24))
                .overlay(RoundedRectangle(cornerRadius: 24).stroke(palette.outline, lineWidth: 1))
            }
            .padding(16)
        }
        .background(palette.background.ignoresSafeArea())
    }
}
