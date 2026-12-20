import SwiftUI
import UIKit

struct MealPhotoFeedView: View {
    @Environment(\.mealGlowPalette) private var palette
    @Bindable var vm: DietTrackerViewModel
    @State private var renderedPoster: UIImage? = nil

    var body: some View {
        let dayMeals = vm.mealsForSelectedDate

        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Text(DateKeyFormatter.displayTitle(for: vm.selectedDateKey))
                        .font(.headline)
                    Spacer()
                    Button {
                        renderPoster(meals: dayMeals)
                    } label: {
                        Label("生成每日海報", systemImage: "square.and.arrow.up")
                            .font(.caption.weight(.semibold))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(palette.primary)
                    .disabled(dayMeals.isEmpty)
                }

                if let poster = renderedPoster {
                    ShareLink(
                        item: Image(uiImage: poster),
                        preview: SharePreview("食光記每日餐點海報", image: Image(uiImage: poster))
                    ) {
                        Label("分享或儲存海報至相簿", systemImage: "photo")
                            .frame(maxWidth: .infinity, minHeight: 42)
                    }
                    .buttonStyle(.bordered)
                }

                if dayMeals.isEmpty {
                    ContentUnavailableView("尚無今日餐點照片", systemImage: "camera")
                        .padding(.top, 40)
                } else {
                    ForEach(dayMeals) { meal in
                        VStack(alignment: .leading, spacing: 8) {
                            if let b64 = meal.photoBase64,
                               let data = Data(base64Encoded: b64),
                               let uiImg = UIImage(data: data) {
                                Image(uiImage: uiImg)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(height: 200)
                                    .frame(maxWidth: .infinity)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                            HStack {
                                Text("\(meal.mealType.displayName) · \(meal.foodName)")
                                    .font(.headline)
                                Spacer()
                                Text("\(Int(meal.nutrition.caloriesKcal.rounded())) kcal")
                                    .font(.headline.monospacedDigit())
                                    .foregroundStyle(palette.primary)
                            }
                        }
                        .padding(14)
                        .background(palette.surface, in: RoundedRectangle(cornerRadius: 20))
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(palette.outline, lineWidth: 1))
                    }
                }
            }
            .padding(16)
        }
        .background(palette.background.ignoresSafeArea())
    }

    @MainActor
    private func renderPoster(meals: [MealEntry]) {
        let total = meals.reduce(.zero) { $0 + $1.nutrition }
        let posterContent = VStack(alignment: .leading, spacing: 16) {
            Text("食光記 MealGlow")
                .font(.headline)
                .foregroundStyle(palette.primary)
            Text(DateKeyFormatter.displayTitle(for: vm.selectedDateKey))
                .font(.title2.bold())
            Text("總熱量 \(Int(total.caloriesKcal.rounded())) / \(Int(vm.goals.caloriesKcal)) kcal")
                .font(.title3.bold().monospacedDigit())
            ForEach(meals) { m in
                HStack {
                    Text("\(m.mealType.displayName) \(m.foodName)")
                    Spacer()
                    Text("\(Int(m.nutrition.caloriesKcal.rounded())) kcal").monospacedDigit()
                }
                .font(.subheadline)
            }
        }
        .padding(28)
        .frame(width: 420)
        .background(palette.background)

        let renderer = ImageRenderer(content: posterContent)
        renderer.scale = 3.0
        renderedPoster = renderer.uiImage
    }
}
