import Foundation
import SwiftData

enum MealType: String, Codable, CaseIterable, Identifiable {
    case breakfast = "BREAKFAST"
    case lunch     = "LUNCH"
    case dinner    = "DINNER"
    case snack     = "SNACK"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .breakfast: return "早餐"
        case .lunch:     return "午餐"
        case .dinner:    return "晚餐"
        case .snack:     return "點心"
        }
    }

    var sortOrder: Int {
        switch self {
        case .breakfast: return 0
        case .lunch:     return 1
        case .dinner:    return 2
        case .snack:     return 3
        }
    }
}

enum EntrySourceType: String, Codable {
    case foodDb           = "FOOD_DB"
    case aiPhoto          = "AI_PHOTO"
    case aiText           = "AI_TEXT"
    case categoryEstimate = "CATEGORY_ESTIMATE"
    case manual           = "MANUAL"

    var displayName: String {
        switch self {
        case .foodDb:           return "食物庫"
        case .aiPhoto:          return "AI 拍照辨識"
        case .aiText:           return "AI 文字估算"
        case .categoryEstimate: return "類型初估"
        case .manual:           return "手動輸入"
        }
    }
}

enum StorageMode: String, Codable {
    case local = "LOCAL"
    case cloud = "CLOUD"
}

enum AppThemeMode: String, Codable, CaseIterable, Identifiable {
    case creamLight = "CREAM_LIGHT"
    case skyBlue    = "SKY_BLUE"
    case darkForest = "DARK_FOREST"
    case system     = "SYSTEM"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .creamLight: return "米白淺色"
        case .skyBlue:    return "天空淺藍"
        case .darkForest: return "深色質感"
        case .system:     return "跟隨系統"
        }
    }
}

enum AiProvider: String, Codable {
    case firebaseDefault = "FIREBASE_DEFAULT"
    case nvidia          = "NVIDIA"
}

enum AiSpeedMode: String, Codable {
    case fast
    case accurate
}

struct NutritionValues: Codable, Equatable {
    var caloriesKcal: Double = 0
    var carbsG: Double = 0
    var proteinG: Double = 0
    var fatG: Double = 0
    var fiberG: Double = 0
    var sugarG: Double = 0
    var saltG: Double = 0

    static let zero = NutritionValues()

    func clamped() -> NutritionValues {
        NutritionValues(
            caloriesKcal: min(10000, max(0, caloriesKcal)),
            carbsG:       min(2000,  max(0, carbsG)),
            proteinG:     min(1000,  max(0, proteinG)),
            fatG:         min(1000,  max(0, fatG)),
            fiberG:       min(500,   max(0, fiberG)),
            sugarG:       min(1000,  max(0, sugarG)),
            saltG:        min(100,   max(0, saltG))
        )
    }

    func scaled(by factor: Double) -> NutritionValues {
        NutritionValues(
            caloriesKcal: (caloriesKcal * factor).rounded(),
            carbsG:       (carbsG * factor * 10).rounded() / 10,
            proteinG:     (proteinG * factor * 10).rounded() / 10,
            fatG:         (fatG * factor * 10).rounded() / 10,
            fiberG:       (fiberG * factor * 10).rounded() / 10,
            sugarG:       (sugarG * factor * 10).rounded() / 10,
            saltG:        (saltG * factor * 100).rounded() / 100
        ).clamped()
    }

    static func + (lhs: NutritionValues, rhs: NutritionValues) -> NutritionValues {
        NutritionValues(
            caloriesKcal: lhs.caloriesKcal + rhs.caloriesKcal,
            carbsG:       lhs.carbsG + rhs.carbsG,
            proteinG:     lhs.proteinG + rhs.proteinG,
            fatG:         lhs.fatG + rhs.fatG,
            fiberG:       lhs.fiberG + rhs.fiberG,
            sugarG:       lhs.sugarG + rhs.sugarG,
            saltG:        lhs.saltG + rhs.saltG
        ).clamped()
    }
}

struct MealEntry: Identifiable, Codable, Equatable {
    var id: String = UUID().uuidString
    var dateKey: String
    var mealType: MealType
    var foodName: String
    var servingText: String
    var nutrition: NutritionValues
    var sourceType: EntrySourceType
    var detailItems: String = ""
    var dietAdvice: String = ""
    var photoPath: String? = nil
    var photoBase64: String? = nil
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
}

struct FoodCatalogItem: Identifiable, Codable, Equatable {
    var id: String = UUID().uuidString
    var name: String
    var category: String
    var servingText: String
    var nutrition: NutritionValues
    var isCustom: Bool = false
}

struct DailyNutritionGoals: Codable, Equatable {
    var caloriesKcal: Double = 2000
    var carbsG: Double = 250
    var proteinG: Double = 90
    var fatG: Double = 65
    var fiberG: Double = 25
    var sugarG: Double = 45
    var saltG: Double = 6.0

    static let balanced = DailyNutritionGoals(
        caloriesKcal: 2000, carbsG: 250, proteinG: 90, fatG: 65, fiberG: 25, sugarG: 45, saltG: 6.0
    )
    static let fatLossHighProtein = DailyNutritionGoals(
        caloriesKcal: 1650, carbsG: 160, proteinG: 125, fatG: 50, fiberG: 28, sugarG: 30, saltG: 5.5
    )
    static let lowSugarLowSalt = DailyNutritionGoals(
        caloriesKcal: 1800, carbsG: 185, proteinG: 95, fatG: 60, fiberG: 30, sugarG: 25, saltG: 4.5
    )
}

@Model
final class LocalMealEntity {
    @Attribute(.unique) var id: String
    var dateKey: String
    var mealTypeRaw: String
    var foodName: String
    var servingText: String
    var caloriesKcal: Double
    var carbsG: Double
    var proteinG: Double
    var fatG: Double
    var fiberG: Double
    var sugarG: Double
    var saltG: Double
    var sourceTypeRaw: String
    var detailItems: String
    var dietAdvice: String
    var photoPath: String?
    var photoBase64: String?
    var createdAt: Date
    var updatedAt: Date

    init(from entry: MealEntry) {
        self.id = entry.id
        self.dateKey = entry.dateKey
        self.mealTypeRaw = entry.mealType.rawValue
        self.foodName = entry.foodName
        self.servingText = entry.servingText
        self.caloriesKcal = entry.nutrition.caloriesKcal
        self.carbsG = entry.nutrition.carbsG
        self.proteinG = entry.nutrition.proteinG
        self.fatG = entry.nutrition.fatG
        self.fiberG = entry.nutrition.fiberG
        self.sugarG = entry.nutrition.sugarG
        self.saltG = entry.nutrition.saltG
        self.sourceTypeRaw = entry.sourceType.rawValue
        self.detailItems = entry.detailItems
        self.dietAdvice = entry.dietAdvice
        self.photoPath = entry.photoPath
        self.photoBase64 = entry.photoBase64
        self.createdAt = entry.createdAt
        self.updatedAt = entry.updatedAt
    }

    func toDomain() -> MealEntry {
        MealEntry(
            id: id,
            dateKey: dateKey,
            mealType: MealType(rawValue: mealTypeRaw) ?? .lunch,
            foodName: foodName,
            servingText: servingText,
            nutrition: NutritionValues(
                caloriesKcal: caloriesKcal,
                carbsG: carbsG,
                proteinG: proteinG,
                fatG: fatG,
                fiberG: fiberG,
                sugarG: sugarG,
                saltG: saltG
            ),
            sourceType: EntrySourceType(rawValue: sourceTypeRaw) ?? .manual,
            detailItems: detailItems,
            dietAdvice: dietAdvice,
            photoPath: photoPath,
            photoBase64: photoBase64,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

@Model
final class LocalCustomFoodEntity {
    @Attribute(.unique) var id: String
    var name: String
    var category: String
    var servingText: String
    var caloriesKcal: Double
    var carbsG: Double
    var proteinG: Double
    var fatG: Double
    var fiberG: Double
    var sugarG: Double
    var saltG: Double

    init(from item: FoodCatalogItem) {
        self.id = item.id
        self.name = item.name
        self.category = item.category
        self.servingText = item.servingText
        self.caloriesKcal = item.nutrition.caloriesKcal
        self.carbsG = item.nutrition.carbsG
        self.proteinG = item.nutrition.proteinG
        self.fatG = item.nutrition.fatG
        self.fiberG = item.nutrition.fiberG
        self.sugarG = item.nutrition.sugarG
        self.saltG = item.nutrition.saltG
    }

    func toDomain() -> FoodCatalogItem {
        FoodCatalogItem(
            id: id,
            name: name,
            category: category,
            servingText: servingText,
            nutrition: NutritionValues(
                caloriesKcal: caloriesKcal,
                carbsG: carbsG,
                proteinG: proteinG,
                fatG: fatG,
                fiberG: fiberG,
                sugarG: sugarG,
                saltG: saltG
            ),
            isCustom: true
        )
    }
}

enum DateKeyFormatter {
    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()

    static func string(from date: Date) -> String {
        formatter.string(from: date)
    }

    static func date(from key: String) -> Date {
        formatter.date(from: key) ?? Date()
    }

    static func displayTitle(for key: String) -> String {
        let dt = date(from: key)
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_Hant_TW")
        f.dateFormat = "M月d日 (E)"
        return f.string(from: dt)
    }
}
