import Foundation
import SwiftUI
import Observation
import FirebaseAuth

@Observable
@MainActor
final class DietTrackerViewModel {
    var selectedDateKey: String = DateKeyFormatter.string(from: Date())
    var meals: [MealEntry] = []
    var customFoods: [FoodCatalogItem] = []
    var goals: DailyNutritionGoals = .balanced

    var themeMode: AppThemeMode = .creamLight
    var storageMode: StorageMode = .local
    var aiProvider: AiProvider = .firebaseDefault
    var aiSpeedMode: AiSpeedMode = .fast
    var nvidiaApiKey: String = ""

    var currentUserEmail: String? = nil
    var toastMessage: String? = nil

    private let firestoreService = FirestoreMealService()
    private let firebaseAI = FirebaseNutritionAI()
    private let nvidiaAI = NvidiaVisionAI()
    private var cloudTask: Task<Void, Never>?

    private let localMealsKey = "mealglow_ios_local_meals_v1"
    private let localGoalsKey = "mealglow_ios_local_goals_v1"

    init() {
        loadLocalState()
    }

    var mealsForSelectedDate: [MealEntry] {
        meals
            .filter { $0.dateKey == selectedDateKey }
            .sorted { $0.mealType.sortOrder < $1.mealType.sortOrder }
    }

    func shiftDate(by days: Int) {
        let current = DateKeyFormatter.date(from: selectedDateKey)
        if let next = Calendar.current.date(byAdding: .day, value: days, to: current) {
            selectedDateKey = DateKeyFormatter.string(from: next)
        }
    }

    func goToToday() {
        selectedDateKey = DateKeyFormatter.string(from: Date())
    }

    func addMeal(_ entry: MealEntry) async {
        meals.insert(entry, at: 0)
        saveLocalState()
        if storageMode == .cloud, Auth.auth().currentUser != nil {
            do {
                try await firestoreService.createMeal(entry)
            } catch {
                showToast("雲端同步失敗：\(error.localizedDescription)")
            }
        }
        showToast("已記錄「\(entry.foodName)」")
    }

    func deleteMeal(_ entry: MealEntry) async {
        meals.removeAll { $0.id == entry.id }
        saveLocalState()
        if storageMode == .cloud, Auth.auth().currentUser != nil {
            try? await firestoreService.deleteMeal(id: entry.id)
        }
        showToast("已刪除餐點")
    }

    func updateGoals(_ next: DailyNutritionGoals) async {
        goals = next
        saveLocalState()
        if storageMode == .cloud, Auth.auth().currentUser != nil {
            try? await firestoreService.saveGoals(next)
        }
        showToast("已更新每日營養目標")
    }

    func signInWithGoogleAndSync() async {
        do {
            let user = try await GoogleAuthService.signIn()
            currentUserEmail = user.email
            startCloudSyncIfSignedIn()
            showToast("已登入 \(user.email ?? "Google 帳號") 並啟用雲端同步")
        } catch {
            showToast("Google 登入未完成：\(error.localizedDescription)")
        }
    }

    func startCloudSyncIfSignedIn() {
        guard let user = Auth.auth().currentUser else { return }
        currentUserEmail = user.email
        storageMode = .cloud
        cloudTask?.cancel()
        cloudTask = Task {
            do {
                for try await remoteMeals in firestoreService.observeMeals(uid: user.uid) {
                    self.meals = remoteMeals
                }
            } catch {
                self.showToast("雲端監聽中斷：\(error.localizedDescription)")
            }
        }
    }

    func stopCloudSync() {
        cloudTask?.cancel()
        cloudTask = nil
        storageMode = .local
        try? Auth.auth().signOut()
        currentUserEmail = nil
        showToast("已切回本機儲存模式")
    }

    func estimateMeal(text: String, image: UIImage?) async throws -> AiEstimationResult {
        if aiProvider == .nvidia {
            let prompt = "台灣營養師估算以下飲食的七大營養素，輸出精簡 JSON：\(text)"
            return try await nvidiaAI.estimate(prompt: prompt, image: image, apiKey: nvidiaApiKey)
        }
        if let image {
            return try await firebaseAI.estimateFromPhoto(image, extraHint: text, speed: aiSpeedMode)
        }
        return try await firebaseAI.estimateFromText(text, speed: aiSpeedMode)
    }

    func streamAdvice(summary: String, nutrition: NutritionValues) -> AsyncThrowingStream<String, Error> {
        firebaseAI.streamDietAdvice(mealSummary: summary, nutrition: nutrition)
    }

    func showToast(_ message: String) {
        toastMessage = message
        Task {
            try? await Task.sleep(for: .seconds(3))
            if self.toastMessage == message {
                self.toastMessage = nil
            }
        }
    }

    private func loadLocalState() {
        if let data = UserDefaults.standard.data(forKey: localMealsKey),
           let decoded = try? JSONDecoder().decode([MealEntry].self, from: data) {
            meals = decoded
        }
        if let data = UserDefaults.standard.data(forKey: localGoalsKey),
           let decoded = try? JSONDecoder().decode(DailyNutritionGoals.self, from: data) {
            goals = decoded
        }
    }

    private func saveLocalState() {
        if let data = try? JSONEncoder().encode(meals) {
            UserDefaults.standard.set(data, forKey: localMealsKey)
        }
        if let data = try? JSONEncoder().encode(goals) {
            UserDefaults.standard.set(data, forKey: localGoalsKey)
        }
    }
}
