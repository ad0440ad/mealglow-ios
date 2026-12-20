import SwiftUI

struct TodayView: View {
    @Environment(\.mealGlowPalette) private var palette
    let dateTitle: String
    let meals: [MealEntry]
    let goals: DailyNutritionGoals
    let onPrevDay: () -> Void
    let onNextDay: () -> Void
    let onOpenAddMeal: (MealType) -> Void
    let onDeleteMeal: (MealEntry) -> Void

    private var totals: NutritionValues {
        meals.reduce(.zero) { $0 + $1.nutrition }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                dateSwitcherBar
                calorieRingCard
                nutrientBreakdownCard

                ForEach(MealType.allCases) { type in
                    mealSectionCard(type: type, items: meals.filter { $0.mealType == type })
                }
            }
            .padding(16)
        }
        .background(palette.background.ignoresSafeArea())
    }

    private var dateSwitcherBar: some View {
        HStack {
            Button(action: onPrevDay) {
                Image(systemName: "chevron.left")
                    .frame(width: 40, height: 40)
            }
            Spacer()
            Text(dateTitle)
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(palette.onBackground)
            Spacer()
            Button(action: onNextDay) {
                Image(systemName: "chevron.right")
                    .frame(width: 40, height: 40)
            }
        }
        .foregroundStyle(palette.primary)
        .padding(.horizontal, 8)
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.outline, lineWidth: 1))
    }

    private var calorieRingCard: some View {
        let ratio = goals.caloriesKcal > 0 ? totals.caloriesKcal / goals.caloriesKcal : 0
        let isOver = totals.caloriesKcal > goals.caloriesKcal
        let delta = Int(abs(goals.caloriesKcal - totals.caloriesKcal).rounded())

        return HStack(spacing: 20) {
            ZStack {
                Circle()
                    .stroke(palette.surfaceLow, lineWidth: 14)
                Circle()
                    .trim(from: 0, to: min(1.0, ratio))
                    .stroke(
                        isOver ? MealGlowPalette.calorieOver : MealGlowPalette.calorieOk,
                        style: StrokeStyle(lineWidth: 14, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 0.45), value: ratio)

                VStack(spacing: 2) {
                    Text("\(Int(totals.caloriesKcal.rounded()))")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(palette.onBackground)
                    Text("kcal")
                        .font(.caption)
                        .foregroundStyle(palette.onSurfaceVariant)
                }
            }
            .frame(width: 128, height: 128)

            VStack(alignment: .leading, spacing: 8) {
                Text(isOver ? "今日已超出目標" : "今日剩餘熱量")
                    .font(.caption)
                    .foregroundStyle(palette.onSurfaceVariant)
                Text(isOver ? "+\(delta) kcal" : "\(delta) kcal")
                    .font(.system(.title2, design: .rounded).bold())
                    .monospacedDigit()
                    .foregroundStyle(isOver ? MealGlowPalette.calorieOver : palette.primary)
                Text("目標 \(Int(goals.caloriesKcal)) kcal")
                    .font(.caption)
                    .foregroundStyle(palette.onSurfaceVariant)
            }
            Spacer()
        }
        .padding(20)
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(palette.outline, lineWidth: 1))
    }

    private var nutrientBreakdownCard: some View {
        let rows: [(String, Double, Double, Color)] = [
            ("碳水化合物", totals.carbsG,   goals.carbsG,   MealGlowPalette.carbs),
            ("蛋白質",     totals.proteinG, goals.proteinG, MealGlowPalette.protein),
            ("脂肪",       totals.fatG,     goals.fatG,     MealGlowPalette.fat),
            ("膳食纖維",   totals.fiberG,   goals.fiberG,   MealGlowPalette.fiber),
            ("糖",         totals.sugarG,   goals.sugarG,   MealGlowPalette.sugar),
            ("鹽",         totals.saltG,    goals.saltG,    MealGlowPalette.salt)
        ]

        return VStack(alignment: .leading, spacing: 12) {
            Text("七大營養素進度")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(palette.onBackground)

            ForEach(rows, id: \.0) { title, value, target, tint in
                let progress = target > 0 ? min(1.0, value / target) : 0
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(title)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(palette.onBackground)
                        Spacer()
                        Text(String(format: "%.1fg / %.1fg", value, target))
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(palette.onSurfaceVariant)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(palette.surfaceLow)
                            Capsule()
                                .fill(tint)
                                .frame(width: geo.size.width * progress)
                        }
                    }
                    .frame(height: 8)
                }
            }
        }
        .padding(20)
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(palette.outline, lineWidth: 1))
    }

    private func mealSectionCard(type: MealType, items: [MealEntry]) -> some View {
        let sectionKcal = Int(items.reduce(0) { $0 + $1.nutrition.caloriesKcal }.rounded())

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(type.displayName)
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(palette.onBackground)
                Text("\(sectionKcal) kcal")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(palette.onSurfaceVariant)
                Spacer()
                Button {
                    onOpenAddMeal(type)
                } label: {
                    Label("加入", systemImage: "plus")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(palette.primary)
                }
            }

            if items.isEmpty {
                Text("尚未記錄\(type.displayName)")
                    .font(.caption)
                    .foregroundStyle(palette.onSurfaceVariant)
            } else {
                ForEach(items) { item in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(item.foodName)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(palette.onBackground)
                            Spacer()
                            Text("\(Int(item.nutrition.caloriesKcal.rounded())) kcal")
                                .font(.subheadline.weight(.bold).monospacedDigit())
                                .foregroundStyle(palette.primary)
                        }
                        Text("\(item.servingText) · \(item.sourceType.displayName)")
                            .font(.caption)
                            .foregroundStyle(palette.onSurfaceVariant)
                        if !item.dietAdvice.isEmpty {
                            Text(item.dietAdvice)
                                .font(.caption)
                                .foregroundStyle(palette.onBackground)
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(palette.surfaceLow, in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .contextMenu {
                        Button(role: .destructive) {
                            onDeleteMeal(item)
                        } label: {
                            Label("刪除餐點", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .padding(18)
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(palette.outline, lineWidth: 1))
    }
}
