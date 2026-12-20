import Foundation
import UIKit

final class NvidiaVisionAI {
    private let endpoint = URL(string: "https://integrate.api.nvidia.com/v1/chat/completions")!
    private let modelName = "nvidia/nemotron-3.5-super-vl-120b-a12b"

    func estimate(
        prompt: String,
        image: UIImage? = nil,
        apiKey: String
    ) async throws -> AiEstimationResult {
        let trimmedKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedKey.isEmpty else {
            throw NSError(domain: "MealGlow.NVIDIA", code: 400, userInfo: [NSLocalizedDescriptionKey: "請先在設定中輸入 NVIDIA API Key"])
        }

        let content: Any
        if let image,
           let resized = image.resizedToMaxSide(1024),
           let jpeg = resized.jpegData(compressionQuality: 0.82) {
            let dataUri = "data:image/jpeg;base64,\(jpeg.base64EncodedString())"
            content = [
                ["type": "image_url", "image_url": ["url": dataUri]],
                ["type": "text", "text": prompt]
            ]
        } else {
            content = prompt
        }

        let responseData = try await sendRequest(content: content, apiKey: trimmedKey, includeResponseFormat: true)
        guard
            let root = try JSONSerialization.jsonObject(with: responseData) as? [String: Any],
            let choices = root["choices"] as? [[String: Any]],
            let message = choices.first?["message"] as? [String: Any],
            let rawText = message["content"] as? String
        else {
            throw NSError(domain: "MealGlow.NVIDIA", code: 500, userInfo: [NSLocalizedDescriptionKey: "NVIDIA Vision 回傳格式無法解析"])
        }

        let cleaned = rawText
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let start = cleaned.firstIndex(of: "{") ?? cleaned.startIndex
        let end = cleaned.lastIndex(of: "}") ?? cleaned.index(before: cleaned.endIndex)
        let slice = String(cleaned[start...end])
        guard let jsonData = slice.data(using: .utf8) else {
            throw NSError(domain: "MealGlow.NVIDIA", code: 422, userInfo: [NSLocalizedDescriptionKey: "JSON 解碼失敗"])
        }
        return try JSONDecoder().decode(AiEstimationResult.self, from: jsonData)
    }

    private func sendRequest(content: Any, apiKey: String, includeResponseFormat: Bool) async throws -> Data {
        var payload: [String: Any] = [
            "model": modelName,
            "messages": [["role": "user", "content": content]],
            "stream": false,
            "temperature": 0.2,
            "max_tokens": 4096,
            "chat_template_kwargs": ["enable_thinking": false]
        ]
        if includeResponseFormat {
            payload["response_format"] = ["type": "json_object"]
        }

        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        req.httpBody = try JSONSerialization.data(withJSONObject: payload)

        let (data, resp) = try await URLSession.shared.data(for: req)
        if let http = resp as? HTTPURLResponse {
            if (http.statusCode == 400 || http.statusCode == 422) && includeResponseFormat {
                return try await sendRequest(content: content, apiKey: apiKey, includeResponseFormat: false)
            }
            if !(200...299).contains(http.statusCode) {
                throw NSError(domain: "MealGlow.NVIDIA", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: "NVIDIA API 錯誤 (HTTP \(http.statusCode))"])
            }
        }
        return data
    }
}
