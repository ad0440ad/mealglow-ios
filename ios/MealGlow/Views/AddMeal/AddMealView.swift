import SwiftUI
import UIKit
import PhotosUI

struct AddMealView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.mealGlowPalette) private var palette
    @Bindable var vm: DietTrackerViewModel

    @State private var mealType: MealType
    @State private var modeTab: Int = 0 // 0: AI, 1: Catalog, 2: Manual

    // AI state
    @State private var textInput = ""
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    @State private var isEstimating = false
    @State private var aiResult: AiEstimationResult? = nil
    @State private var portionMultiplier: Double = 1.0
    @State private var adviceText = ""
    @State private var errorMessage: String? = nil

    // Catalog state
    @State private var searchQuery = ""

    // Manual state
    @State private var manualName = ""
    @State private var manualServing = "1 份"
    @State private var manualCalories = ""
    @State private var manualCarbs = ""
    @State private var manualProtein = ""
    @State private var manualFat = ""
    @State private var manualFiber = ""
    @State private var manualSugar = ""
    @State private var manualSalt = ""

    init(vm: DietTrackerViewModel, initialMealType: MealType) {
        self.vm = vm
        _mealType = State(initialValue: initialMealType)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Picker("餐別", selection: $mealType) {
                    ForEach(MealType.allCases) { type in
                        Text(type.displayName).tag(type)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                Picker("輸入方式", selection: $modeTab) {
                    Text("AI 估算").tag(0)
                    Text("食物庫").tag(1)
                    Text("手動輸入").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                if modeTab == 0 {
                    aiTabView
                } else if modeTab == 1 {
                    catalogTabView
                } else {
                    manualTabView
                }
            }
            .padding(.top, 8)
            .background(palette.background.ignoresSafeArea())
            .navigationTitle("記一餐")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("關閉") { dismiss() }
                }
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        selectedImage = img
                    }
                }
            }
        }
    }

    private var aiTabView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    if let img = selectedImage {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 180)
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    } else {
                        Label("從相簿選擇餐點照片", systemImage: "photo.badge.plus")
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(palette.surfaceLow, in: RoundedRectangle(cornerRadius: 14))
                    }
                }

                TextField("輸入餐點描述或補充說明（例如：烤雞腿便當飯少一半）", text: $textInput, axis: .vertical)
                    .lineLimit(2...4)
                    .padding(12)
                    .background(palette.surface, in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.outline, lineWidth: 1))

                Button {
                    Task { await runAiEstimate() }
                } label: {
                    HStack {
                        if isEstimating { ProgressView().tint(.white) }
                        Text(isEstimating ? "AI 台灣營養師估算中..." : "開始 AI 營養估算")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity, minHeight: 46)
                    .background(palette.primary, in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(.white)
                }
                .disabled(isEstimating || (selectedImage == nil && textInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty))

                if let err = errorMessage {
                    Text(err)
                        .font(.caption)
                        .foregroundStyle(palette.error)
                }

                if let result = aiResult {
                    let rawTotal = result.items.reduce(.zero) { $0 + $1.nutritionValues }
                    let scaled = rawTotal.scaled(by: portionMultiplier)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(result.mainDishName)
                                .font(.headline)
                            Spacer()
                            Text("\(Int(scaled.caloriesKcal.rounded())) kcal")
                                .font(.headline.monospacedDigit())
                                .foregroundStyle(palette.primary)
                        }

                        HStack {
                            Text("份量倍率：\(String(format: "%.2gx", portionMultiplier))")
                                .font(.caption)
                            Slider(value: $portionMultiplier, in: 0.5...2.0, step: 0.25)
                        }

                        Text(String(format: "碳水 %.1fg · 蛋白 %.1fg · 脂肪 %.1fg · 纖維 %.1fg · 糖 %.1fg · 鹽 %.1fg",
                                    scaled.carbsG, scaled.proteinG, scaled.fatG, scaled.fiberG, scaled.sugarG, scaled.saltG))
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(palette.onSurfaceVariant)

                        if !adviceText.isEmpty {
                            Text(adviceText)
                                .font(.caption)
                                .padding(10)
                                .background(palette.surfaceLow, in: RoundedRectangle(cornerRadius: 12))
                        }

                        Button {
                            Task {
                                let detail = result.items.map { "\($0.foodName)（\($0.servingText)）：\(Int($0.caloriesKcal)) kcal" }.joined(separator: "\n")
                                let entry = MealEntry(
                                    dateKey: vm.selectedDateKey,
                                    mealType: mealType,
                                    foodName: result.mainDishName,
                                    servingText: portionMultiplier == 1.0 ? "1 份" : String(format: "1 份 × %.2g", portionMultiplier),
                                    nutrition: scaled,
                                    sourceType: selectedImage != nil ? .aiPhoto : .aiText,
                                    detailItems: detail,
                                    dietAdvice: adviceText,
                                    photoBase64: selectedImage?.compressedBase64ForCloud()
                                )
                                await vm.addMeal(entry)
                                dismiss()
                            }
                        } label: {
                            Text("確認加入\(mealType.displayName)")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(palette.primary, in: RoundedRectangle(cornerRadius: 12))
                                .foregroundStyle(.white)
                        }
                    }
                    .padding(16)
                    .background(palette.surface, in: RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(palette.outline, lineWidth: 1))
                }
            }
            .padding(16)
        }
    }

    private var catalogTabView: some View {
        let allFoods = vm.customFoods + BuiltInFoodCatalog.items
        let filtered = searchQuery.isEmpty
            ? allFoods
            : allFoods.filter { $0.name.localizedCaseInsensitiveContains(searchQuery) || $0.category.localizedCaseInsensitiveContains(searchQuery) }

        return List {
            TextField("搜尋台灣常見食物...", text: $searchQuery)
            ForEach(filtered) { food in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(food.name).font(.subheadline.weight(.semibold))
                        Text("\(food.category) · \(food.servingText)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(Int(food.nutrition.caloriesKcal)) kcal")
                        .font(.subheadline.bold().monospacedDigit())
                        .foregroundStyle(palette.primary)
                    Button {
                        Task {
                            let entry = MealEntry(
                                dateKey: vm.selectedDateKey,
                                mealType: mealType,
                                foodName: food.name,
                                servingText: food.servingText,
                                nutrition: food.nutrition,
                                sourceType: .foodDb
                            )
                            await vm.addMeal(entry)
                            dismiss()
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(palette.primary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var manualTabView: some View {
        Form {
            Section("基本資訊") {
                TextField("餐點名稱", text: $manualName)
                TextField("份量（例如：1 碗）", text: $manualServing)
            }
            Section("七大營養素") {
                TextField("熱量 (kcal)", text: $manualCalories).keyboardType(.decimalPad)
                TextField("碳水 (g)", text: $manualCarbs).keyboardType(.decimalPad)
                TextField("蛋白質 (g)", text: $manualProtein).keyboardType(.decimalPad)
                TextField("脂肪 (g)", text: $manualFat).keyboardType(.decimalPad)
                TextField("膳食纖維 (g)", text: $manualFiber).keyboardType(.decimalPad)
                TextField("糖 (g)", text: $manualSugar).keyboardType(.decimalPad)
                TextField("鹽 (g)", text: $manualSalt).keyboardType(.decimalPad)
            }
            Button("儲存餐點") {
                guard !manualName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
                let nutrition = NutritionValues(
                    caloriesKcal: Double(manualCalories) ?? 0,
                    carbsG:       Double(manualCarbs) ?? 0,
                    proteinG:     Double(manualProtein) ?? 0,
                    fatG:         Double(manualFat) ?? 0,
                    fiberG:       Double(manualFiber) ?? 0,
                    sugarG:       Double(manualSugar) ?? 0,
                    saltG:        Double(manualSalt) ?? 0
                ).clamped()
                Task {
                    let entry = MealEntry(
                        dateKey: vm.selectedDateKey,
                        mealType: mealType,
                        foodName: manualName,
                        servingText: manualServing.isEmpty ? "1 份" : manualServing,
                        nutrition: nutrition,
                        sourceType: .manual
                    )
                    await vm.addMeal(entry)
                    dismiss()
                }
            }
        }
    }

    private func runAiEstimate() async {
        isEstimating = true
        errorMessage = nil
        adviceText = ""
        do {
            let result = try await vm.estimateMeal(text: textInput, image: selectedImage)
            aiResult = result
            portionMultiplier = 1.0
            let total = result.items.reduce(.zero) { $0 + $1.nutritionValues }
            let summary = "\(result.mainDishName)：\(result.items.map(\.foodName).joined(separator: "、"))"
            Task {
                do {
                    for try await delta in vm.streamAdvice(summary: summary, nutrition: total) {
                        adviceText += delta
                    }
                } catch {
                    // 忽略串流建議中斷
                }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isEstimating = false
    }
}
