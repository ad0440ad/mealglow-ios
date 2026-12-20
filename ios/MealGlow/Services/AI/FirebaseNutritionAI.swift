import Foundation
import UIKit
import FirebaseAI

struct AiEstimatedItem: Codable, Identifiable {
    var id: String { "\(foodName)-\(servingText)-\(caloriesKcal)" }
    let foodName: String
    let servingText: String
    let caloriesKcal: Double
    let carbsG: Double
    let proteinG: Double
    let fatG: Double
    let fiberG: Double
    let sugarG: Double
    let saltG: Double
    let note: String?

    var nutritionValues: NutritionValues {
        NutritionValues(
            caloriesKcal: caloriesKcal,
            carbsG: carbsG,
            proteinG: proteinG,
            fatG: fatG,
            fiberG: fiberG,
            sugarG: sugarG,
            saltG: saltG
        ).clamped()
    }
}

struct AiEstimationResult: Codable {
    let mainDishName: String
    let items: [AiEstimatedItem]
}

final class FirebaseNutritionAI {
    private let ai = FirebaseAI.firebaseAI(backend: .googleAI())

    private func makeModel(name: String, temperature: Float) -> GenerativeModel {
        let config = GenerationConfig(
            temperature: temperature,
            responseMIMEType: "application/json"
        )
        return ai.generativeModel(modelName: name, generationConfig: config)
    }

    func estimateFromText(_ description: String, speed: AiSpeedMode) async throws -> AiEstimationResult {
        let prompt = """
        台灣營養師估算以下飲食的七大營養素，輸出精簡 JSON：
        飲食：\(description)
        規則：繁體中文命名與常見份量；所有數值>=0；鹽(saltG)=鈉mg÷400；note 無特殊提醒可省略。
        JSON 格式：{"mainDishName":"主餐名","items":[{"foodName":"","servingText":"","caloriesKcal":0,"carbsG":0,"proteinG":0,"fatG":0,"fiberG":0,"sugarG":0,"saltG":0,"note":""}]}
        """
        return try await generateWithFallback(speed: speed) { model in
            try await model.generateContent(prompt)
        }
    }

    func estimateFromPhoto(_ image: UIImage, extraHint: String = "", speed: AiSpeedMode) async throws -> AiEstimationResult {
        let maxSide: CGFloat = (speed == .fast) ? 640 : 896
        let quality: CGFloat = (speed == .fast) ? 0.72 : 0.80
        guard let resized = image.resizedToMaxSide(maxSide),
              let jpegData = resized.jpegData(compressionQuality: quality),
              let compressedImage = UIImage(data: jpegData) else {
            throw NSError(domain: "MealGlow.AI", code: 400, userInfo: [NSLocalizedDescriptionKey: "照片壓縮失敗"])
        }

        let hintLine = extraHint.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? ""
            : "\n補充說明：\(extraHint)"

        let prompt = """
        台灣營養師辨識照片中的所有餐點並估算七大營養素，輸出精簡 JSON。\(hintLine)
        規則：
        mainDishName 填主餐名，items 依序列出主餐與主要配菜/飲品（繁體中文）。
        估算熱量(kcal)、碳水、蛋白、脂肪、膳食纖維、糖(g)、鹽(g；鈉mg÷400)，note 無必要可省略。
        若有補充說明請優先依補充說明估算；若無補充說明且照片完全無食物或飲品，回傳空 items。
        JSON 格式：{"mainDishName":"主餐名","items":[{"foodName":"","servingText":"","caloriesKcal":0,"carbsG":0,"proteinG":0,"fatG":0,"fiberG":0,"sugarG":0,"saltG":0,"note":""}]}
        """

        return try await generateWithFallback(speed: speed) { model in
            try await model.generateContent(compressedImage, prompt)
        }
    }

    func recalculateWithCorrection(previousSummary: String, correctionText: String, speed: AiSpeedMode) async throws -> AiEstimationResult {
        let prompt = """
        台灣營養師依使用者修正重新計算七大營養素，輸出精簡 JSON。
        前次：\(previousSummary)
        使用者修正（最高準則）：\(correctionText)
        規則：依修正替換錯誤品項/烹調/甜度/份量；保留未被推翻項目；mainDishName 填主餐名；鹽=鈉mg÷400；note 簡註修正重點即可。
        JSON 格式：{"mainDishName":"主餐名","items":[{"foodName":"","servingText":"","caloriesKcal":0,"carbsG":0,"proteinG":0,"fatG":0,"fiberG":0,"sugarG":0,"saltG":0,"note":""}]}
        """
        return try await generateWithFallback(speed: speed) { model in
            try await model.generateContent(prompt)
        }
    }

    func streamDietAdvice(mealSummary: String, nutrition: NutritionValues) -> AsyncThrowingStream<String, Error> {
        let prompt = """
        你是親切的台灣營養師，請針對以下這餐寫一小段繁體中文飲食建議（40～65字、純文字勿用條列或標題）：
        餐點：\(mealSummary)
        總營養：熱量 \(Int(nutrition.caloriesKcal.rounded())) kcal、碳水 \(nutrition.carbsG)g、蛋白 \(nutrition.proteinG)g、脂肪 \(nutrition.fatG)g、纖維 \(nutrition.fiberG)g、糖 \(nutrition.sugarG)g、鹽 \(nutrition.saltG)g
        先點出這餐的營養亮點或需留意處，再給一個實用的搭配或下一餐平衡小建議。
        """

        let model = ai.generativeModel(
            modelName: "gemini-3.5-flash-lite",
            generationConfig: GenerationConfig(temperature: 0.35)
        )

        return AsyncThrowingStream { continuation in
            Task {
                do {
                    let stream = try model.generateContentStream(prompt)
                    for try await chunk in stream {
                        if let text = chunk.text, !text.isEmpty {
                            continuation.yield(text)
                        }
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    private func generateWithFallback(
        speed: AiSpeedMode,
        execute: (GenerativeModel) async throws -> GenerateContentResponse
    ) async throws -> AiEstimationResult {
        let primary = speed == .fast
            ? makeModel(name: "gemini-3.5-flash-lite", temperature: 0.15)
            : makeModel(name: "gemini-3.8-flash",      temperature: 0.20)

        let fallback = speed == .fast
            ? makeModel(name: "gemini-3.8-flash",      temperature: 0.20)
            : makeModel(name: "gemini-3.5-flash-lite", temperature: 0.15)

        let response: GenerateContentResponse
        do {
            response = try await execute(primary)
        } catch {
            response = try await execute(fallback)
        }

        guard let rawText = response.text else {
            throw NSError(domain: "MealGlow.AI", code: 500, userInfo: [NSLocalizedDescriptionKey: "AI 未回傳文字結果"])
        }
        return try decodeEstimationJSON(from: rawText)
    }

    private func decodeEstimationJSON(from raw: String) throws -> AiEstimationResult {
        let cleaned = raw
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let start = cleaned.firstIndex(of: "{") ?? cleaned.startIndex
        let end = cleaned.lastIndex(of: "}") ?? cleaned.index(before: cleaned.endIndex)
        let jsonSlice = String(cleaned[start...end])

        guard let data = jsonSlice.data(using: .utf8) else {
            throw NSError(domain: "MealGlow.AI", code: 422, userInfo: [NSLocalizedDescriptionKey: "JSON 編碼錯誤"])
        }
        return try JSONDecoder().decode(AiEstimationResult.self, from: data)
    }
}

extension UIImage {
    func resizedToMaxSide(_ maxSide: CGFloat) -> UIImage? {
        let longest = max(size.width, size.height)
        guard longest > maxSide else { return self }
        let scale = maxSide / longest
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: newSize))
        }
    }

    func compressedBase64ForCloud(maxChars: Int = 265_000) -> String? {
        let candidates: [(CGFloat, CGFloat)] = [
            (720, 0.72),
            (600, 0.64),
            (480, 0.56),
            (380, 0.50)
        ]
        for (side, quality) in candidates {
            if let resized = resizedToMaxSide(side),
               let data = resized.jpegData(compressionQuality: quality) {
                let b64 = data.base64EncodedString()
                if b64.count <= maxChars {
                    return b64
                }
            }
        }
        return nil
    }
}
