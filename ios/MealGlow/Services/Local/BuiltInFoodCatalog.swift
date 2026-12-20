import Foundation

enum BuiltInFoodCatalog {
    static let items: [FoodCatalogItem] = [
        FoodCatalogItem(id: "tw_bento_chicken", name: "烤雞腿便當", category: "便當主食", servingText: "1 份",
                        nutrition: NutritionValues(caloriesKcal: 740, carbsG: 86, proteinG: 38, fatG: 26, fiberG: 4.5, sugarG: 6, saltG: 2.8)),
        FoodCatalogItem(id: "tw_bento_healthy", name: "舒肥雞胸健康餐盒", category: "便當主食", servingText: "1 盒",
                        nutrition: NutritionValues(caloriesKcal: 520, carbsG: 56, proteinG: 42, fatG: 13, fiberG: 7.5, sugarG: 4, saltG: 1.7)),
        FoodCatalogItem(id: "tw_luroufan", name: "滷肉飯（小碗）", category: "便當主食", servingText: "1 碗",
                        nutrition: NutritionValues(caloriesKcal: 430, carbsG: 58, proteinG: 13, fatG: 16, fiberG: 1.2, sugarG: 3.5, saltG: 1.9)),
        FoodCatalogItem(id: "tw_beef_noodle", name: "紅燒牛肉麵", category: "麵食湯品", servingText: "1 碗",
                        nutrition: NutritionValues(caloriesKcal: 680, carbsG: 78, proteinG: 35, fatG: 24, fiberG: 3.5, sugarG: 5.5, saltG: 4.5)),
        FoodCatalogItem(id: "tw_dumplings", name: "高麗菜豬肉水餃", category: "麵食湯品", servingText: "10 顆",
                        nutrition: NutritionValues(caloriesKcal: 530, carbsG: 64, proteinG: 23, fatG: 20, fiberG: 3.4, sugarG: 3.0, saltG: 2.5)),
        FoodCatalogItem(id: "tw_danbing_tuna", name: "鮪魚玉米蛋餅", category: "早餐店", servingText: "1 份",
                        nutrition: NutritionValues(caloriesKcal: 385, carbsG: 36, proteinG: 19, fatG: 18, fiberG: 2.0, sugarG: 3.0, saltG: 1.8)),
        FoodCatalogItem(id: "tw_toast_pork", name: "里肌豬排蛋吐司", category: "早餐店", servingText: "1 份",
                        nutrition: NutritionValues(caloriesKcal: 410, carbsG: 42, proteinG: 24, fatG: 16, fiberG: 2.1, sugarG: 4.5, saltG: 1.8)),
        FoodCatalogItem(id: "tw_cvs_chicken", name: "超商舒肥嫩雞胸", category: "超商輕食", servingText: "1 包",
                        nutrition: NutritionValues(caloriesKcal: 135, carbsG: 2.5, proteinG: 24, fatG: 3.0, fiberG: 0.2, sugarG: 1.0, saltG: 1.2)),
        FoodCatalogItem(id: "tw_cvs_sweet_potato", name: "烤地瓜（中等）", category: "超商輕食", servingText: "1 條",
                        nutrition: NutritionValues(caloriesKcal: 210, carbsG: 48, proteinG: 2.8, fatG: 0.4, fiberG: 5.4, sugarG: 11.0, saltG: 0.1)),
        FoodCatalogItem(id: "tw_soy_milk", name: "無糖高纖豆漿", category: "飲料手搖", servingText: "1 瓶 (400ml)",
                        nutrition: NutritionValues(caloriesKcal: 155, carbsG: 9.5, proteinG: 14, fatG: 6.2, fiberG: 6.0, sugarG: 1.8, saltG: 0.2)),
        FoodCatalogItem(id: "tw_boba_micro", name: "珍珠鮮奶茶（微糖）", category: "飲料手搖", servingText: "1 大杯",
                        nutrition: NutritionValues(caloriesKcal: 430, carbsG: 72, proteinG: 7.0, fatG: 12, fiberG: 0.5, sugarG: 34, saltG: 0.3)),
        FoodCatalogItem(id: "tw_guava", name: "芭樂", category: "水果點心", servingText: "半顆",
                        nutrition: NutritionValues(caloriesKcal: 62, carbsG: 14, proteinG: 1.5, fatG: 0.3, fiberG: 5.2, sugarG: 8.5, saltG: 0)),
        FoodCatalogItem(id: "tw_tea_egg", name: "茶葉蛋", category: "蛋白質配菜", servingText: "1 顆",
                        nutrition: NutritionValues(caloriesKcal: 75, carbsG: 1.0, proteinG: 6.5, fatG: 5.0, fiberG: 0, sugarG: 0.4, saltG: 0.5)),
        FoodCatalogItem(id: "tw_blanched_veg", name: "燙青菜（少肉燥）", category: "蛋白質配菜", servingText: "1 盤",
                        nutrition: NutritionValues(caloriesKcal: 75, carbsG: 6.5, proteinG: 3.2, fatG: 4.0, fiberG: 3.8, sugarG: 1.5, saltG: 0.9))
    ]
}
