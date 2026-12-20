import Foundation
import FirebaseAuth
import FirebaseFirestore

final class FirestoreMealService {
    static var databaseName: String {
        if let configured = Bundle.main.object(forInfoDictionaryKey: "MEALGLOW_FIRESTORE_DB_ID") as? String,
           !configured.isEmpty,
           configured != "PLACEHOLDER_FIRESTORE_DB_ID" {
            return configured
        }
        return "(default)"
    }

    private let db: Firestore

    init() {
        self.db = Firestore.firestore(database: Self.databaseName)
    }

    private func requireUid() throws -> String {
        guard let uid = Auth.auth().currentUser?.uid, !uid.isEmpty else {
            throw NSError(domain: "MealGlow.Auth", code: 401, userInfo: [NSLocalizedDescriptionKey: "尚未完成 Google 登入"])
        }
        return uid
    }

    private func sanitizeId(_ raw: String) -> String {
        let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-")
        let filtered = String(raw.unicodeScalars.filter { allowed.contains($0) }.prefix(128))
        return filtered.isEmpty ? UUID().uuidString : filtered
    }

    func observeMeals(uid: String) -> AsyncThrowingStream<[MealEntry], Error> {
        AsyncThrowingStream { continuation in
            let query = db.collection("users/\(uid)/meal_entries")
                .whereField("userId", isEqualTo: uid)
                .limit(to: 500)

            let listener = query.addSnapshotListener { snapshot, error in
                if let error {
                    continuation.finish(throwing: error)
                    return
                }
                let entries: [MealEntry] = (snapshot?.documents ?? []).compactMap { doc in
                    let d = doc.data()
                    guard
                        let dateKey = d["dateKey"] as? String,
                        let mealRaw = d["mealType"] as? String,
                        let mealType = MealType(rawValue: mealRaw),
                        let foodName = d["foodName"] as? String,
                        let servingText = d["servingText"] as? String
                    else { return nil }

                    let sourceRaw = (d["sourceType"] as? String) ?? EntrySourceType.manual.rawValue
                    let nutrition = NutritionValues(
                        caloriesKcal: (d["caloriesKcal"] as? NSNumber)?.doubleValue ?? 0,
                        carbsG:       (d["carbsG"] as? NSNumber)?.doubleValue ?? 0,
                        proteinG:     (d["proteinG"] as? NSNumber)?.doubleValue ?? 0,
                        fatG:         (d["fatG"] as? NSNumber)?.doubleValue ?? 0,
                        fiberG:       (d["fiberG"] as? NSNumber)?.doubleValue ?? 0,
                        sugarG:       (d["sugarG"] as? NSNumber)?.doubleValue ?? 0,
                        saltG:        (d["saltG"] as? NSNumber)?.doubleValue ?? 0
                    ).clamped()

                    return MealEntry(
                        id: doc.documentID,
                        dateKey: dateKey,
                        mealType: mealType,
                        foodName: foodName,
                        servingText: servingText,
                        nutrition: nutrition,
                        sourceType: EntrySourceType(rawValue: sourceRaw) ?? .manual,
                        detailItems: (d["detailItems"] as? String) ?? "",
                        dietAdvice: (d["dietAdvice"] as? String) ?? "",
                        photoPath: nil,
                        photoBase64: d["photoBase64"] as? String,
                        createdAt: (d["createdAt"] as? Timestamp)?.dateValue() ?? Date(),
                        updatedAt: (d["updatedAt"] as? Timestamp)?.dateValue() ?? Date()
                    )
                }.sorted { $0.createdAt > $1.createdAt }

                continuation.yield(entries)
            }

            continuation.onTermination = { _ in
                listener.remove()
            }
        }
    }

    func createMeal(_ entry: MealEntry) async throws {
        let uid = try requireUid()
        let entryId = sanitizeId(entry.id)
        let n = entry.nutrition.clamped()

        var data: [String: Any] = [
            "userId":       uid,
            "dateKey":      entry.dateKey,
            "mealType":     entry.mealType.rawValue,
            "foodName":     String(entry.foodName.trimmingCharacters(in: .whitespacesAndNewlines).prefix(120)),
            "servingText":  String(entry.servingText.trimmingCharacters(in: .whitespacesAndNewlines).prefix(60)),
            "caloriesKcal": n.caloriesKcal,
            "carbsG":       n.carbsG,
            "proteinG":     n.proteinG,
            "fatG":         n.fatG,
            "fiberG":       n.fiberG,
            "sugarG":       n.sugarG,
            "saltG":        n.saltG,
            "sourceType":   entry.sourceType.rawValue,
            "createdAt":    FieldValue.serverTimestamp(),
            "updatedAt":    FieldValue.serverTimestamp()
        ]

        if !entry.detailItems.isEmpty {
            data["detailItems"] = String(entry.detailItems.prefix(2000))
        }
        if !entry.dietAdvice.isEmpty {
            data["dietAdvice"] = String(entry.dietAdvice.prefix(1000))
        }
        if let base64 = entry.photoBase64, !base64.isEmpty, base64.count <= 280_000 {
            data["photoBase64"] = base64
        }

        try await db.document("users/\(uid)/meal_entries/\(entryId)").setData(data)
    }

    func updateMeal(_ entry: MealEntry) async throws {
        let uid = try requireUid()
        let entryId = sanitizeId(entry.id)
        let n = entry.nutrition.clamped()

        var patch: [String: Any] = [
            "dateKey":      entry.dateKey,
            "mealType":     entry.mealType.rawValue,
            "foodName":     String(entry.foodName.trimmingCharacters(in: .whitespacesAndNewlines).prefix(120)),
            "servingText":  String(entry.servingText.trimmingCharacters(in: .whitespacesAndNewlines).prefix(60)),
            "caloriesKcal": n.caloriesKcal,
            "carbsG":       n.carbsG,
            "proteinG":     n.proteinG,
            "fatG":         n.fatG,
            "fiberG":       n.fiberG,
            "sugarG":       n.sugarG,
            "saltG":        n.saltG,
            "sourceType":   entry.sourceType.rawValue,
            "detailItems":  String(entry.detailItems.prefix(2000)),
            "dietAdvice":   String(entry.dietAdvice.prefix(1000)),
            "updatedAt":    FieldValue.serverTimestamp()
        ]

        if let base64 = entry.photoBase64, !base64.isEmpty, base64.count <= 280_000 {
            patch["photoBase64"] = base64
        } else {
            patch["photoBase64"] = NSNull()
        }

        try await db.document("users/\(uid)/meal_entries/\(entryId)").updateData(patch)
    }

    func deleteMeal(id: String) async throws {
        let uid = try requireUid()
        try await db.document("users/\(uid)/meal_entries/\(sanitizeId(id))").delete()
    }

    func saveGoals(_ goals: DailyNutritionGoals) async throws {
        let uid = try requireUid()
        let ref = db.document("users/\(uid)/settings/goals")
        let snapshot = try await ref.getDocument()

        let baseFields: [String: Any] = [
            "caloriesKcal": min(10000, max(500, goals.caloriesKcal)),
            "carbsG":       min(2000,  max(0, goals.carbsG)),
            "proteinG":     min(1000,  max(0, goals.proteinG)),
            "fatG":         min(1000,  max(0, goals.fatG)),
            "fiberG":       min(500,   max(0, goals.fiberG)),
            "sugarG":       min(1000,  max(0, goals.sugarG)),
            "saltG":        min(100,   max(0, goals.saltG)),
            "updatedAt":    FieldValue.serverTimestamp()
        ]

        if snapshot.exists {
            try await ref.updateData(baseFields)
        } else {
            var createFields = baseFields
            createFields["userId"] = uid
            createFields["createdAt"] = FieldValue.serverTimestamp()
            try await ref.setData(createFields)
        }
    }
}
