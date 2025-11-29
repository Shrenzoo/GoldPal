import Foundation
import UIKit
// Username: user1, Password: pass1import UIKit

enum GeminiError: Error, LocalizedError {
    case apiKeyMissing
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .apiKeyMissing:
            return "Missing API key. Please set it in Settings."
        case .invalidResponse:
            return "Invalid response from AI."
        }
    }
}

final class GoogleGeminiService {
    static let shared = GoogleGeminiService()
    private init() {}

    // GoldPal style: short, simple, friendly language for older adults
    private let styleInstruction = "You are GoldPal AI. Speak simply for older adults. Use short sentences (2–3). Avoid jargon and technical terms. Prefer everyday words. Keep answers under 80 words unless asked for more. Be warm, clear, and encouraging. If a request is vague or ambiguous, ask a brief clarifying question before acting (for example: if the user says ‘add something to my journal’, ask what to add). Use any conversation or journal context provided."

    private var useOpenRouter: Bool { !APIConfig.openRouterAPIKey.isEmpty }

    private enum API {
        // Google Gemini API (v1)
        static let googleTextURL = URL(string: "https://generativelanguage.googleapis.com/v1/models/gemini-1.5-flash:generateContent")!
        static let googleVisionURL = URL(string: "https://generativelanguage.googleapis.com/v1/models/gemini-1.5-flash:generateContent")!

        // OpenRouter (OpenAI-compatible) chat completions endpoint
        static let openRouterChatURL = URL(string: "https://openrouter.ai/api/v1/chat/completions")!
        static let openRouterModelPrimary = "deepseek/deepseek-chat"
        static let openRouterModelFallback = "deepseek/deepseek-r1:free"
    }

    // Gemini API structures
    private struct RequestBody: Codable {
        let contents: [Content]
        
        struct Content: Codable {
            let role: String
            let parts: [Part]
        }
        
        struct Part: Codable {
            let text: String?
            let inlineData: InlineData?
        }
        
        struct InlineData: Codable {
            let mimeType: String
            let data: String
        }
    }

    private struct ResponseBody: Codable {
        struct Candidate: Codable {
            struct Content: Codable {
                struct Part: Codable { 
                    let text: String? 
                }
                let parts: [Part]
            }
            let content: Content
        }
        let candidates: [Candidate]?
    }

    private struct ORChatRequest: Codable {
        struct Message: Codable { let role: String; let content: String }
        let model: String
        let messages: [Message]
    }

    private struct ORChatResponse: Codable {
        struct Choice: Codable {
            struct Message: Codable { let role: String; let content: String }
            let message: Message
        }
        let choices: [Choice]
    }

    // MARK: - Text-only chat
    func sendMessage(_ prompt: String, completion: @escaping (Result<String, Error>) -> Void) {
        let orKey = APIConfig.openRouterAPIKey
        let gKey = APIConfig.googleGeminiAPIKey
        if orKey.isEmpty && gKey.isEmpty { 
            completion(.failure(GeminiError.apiKeyMissing))
            return
        }

        if !orKey.isEmpty {
            func performRequest(using model: String, triedFallback: Bool) {
                var request = URLRequest(url: API.openRouterChatURL)
                request.httpMethod = "POST"
                request.addValue("application/json", forHTTPHeaderField: "Content-Type")
                request.addValue("application/json", forHTTPHeaderField: "Accept")
                request.addValue("Bearer \(orKey)", forHTTPHeaderField: "Authorization")
                // Required by OpenRouter: Referer and Title
                request.addValue(APIConfig.openRouterReferer, forHTTPHeaderField: "HTTP-Referer")
                request.addValue(APIConfig.openRouterAppName, forHTTPHeaderField: "X-Title")

                let body = ORChatRequest(
                    model: model,
                    messages: [
                        .init(role: "system", content: styleInstruction),
                        .init(role: "user", content: prompt)
                    ]
                )
                do { request.httpBody = try JSONEncoder().encode(body) } catch { completion(.failure(error)); return }

                URLSession.shared.dataTask(with: request) { data, _, error in
                    if let error = error { completion(.failure(error)); return }
                    guard let data = data else { completion(.failure(GeminiError.invalidResponse)); return }

                    if let json = String(data: data, encoding: .utf8) { print("🔍 OpenRouter Response: \(json)") }

                    // Robust error extraction: { error: { message: ... } } or { error: "..." }
                    if let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                        if let errObj = root["error"] as? [String: Any], let msg = errObj["message"] as? String {
                            let lower = msg.lowercased()
                            if !triedFallback && (lower.contains("model") || lower.contains("not found") || lower.contains("unsupported")) {
                                performRequest(using: API.openRouterModelFallback, triedFallback: true)
                                return
                            }
                            completion(.failure(NSError(domain: "OpenRouter", code: (errObj["code"] as? Int) ?? -1, userInfo: [NSLocalizedDescriptionKey: msg])))
                            return
                        } else if let errStr = root["error"] as? String {
                            let lower = errStr.lowercased()
                            if !triedFallback && (lower.contains("model") || lower.contains("not found") || lower.contains("unsupported")) {
                                performRequest(using: API.openRouterModelFallback, triedFallback: true)
                                return
                            }
                            completion(.failure(NSError(domain: "OpenRouter", code: -1, userInfo: [NSLocalizedDescriptionKey: errStr])))
                            return
                        }
                    }

                    do {
                        let res = try JSONDecoder().decode(ORChatResponse.self, from: data)
                        let text = res.choices.first?.message.content ?? ""
                        if text.isEmpty { completion(.failure(GeminiError.invalidResponse)) } else { completion(.success(text)) }
                    } catch {
                        completion(.failure(GeminiError.invalidResponse))
                    }
                }.resume()
            }

            // First try primary model; fall back automatically if needed
            performRequest(using: API.openRouterModelPrimary, triedFallback: false)
            return
        } else {
            // Use Google Gemini fallback
            var request = URLRequest(url: URL(string: API.googleTextURL.absoluteString + "?key=\(gKey)")!)
            request.httpMethod = "POST"
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")

            let combinedPrompt = styleInstruction + "\n\n" + prompt
            let body = RequestBody(contents: [
                .init(role: "user", parts: [.init(text: combinedPrompt, inlineData: nil)])
            ])

            do { 
                request.httpBody = try JSONEncoder().encode(body)
            } catch {
                completion(.failure(error))
                return
            }

            URLSession.shared.dataTask(with: request) { data, response, error in
                if let error = error { 
                    completion(.failure(error))
                    return 
                }
                
                guard let data = data else { 
                    completion(.failure(GeminiError.invalidResponse))
                    return 
                }
                
                // Log response for debugging
                if let jsonString = String(data: data, encoding: .utf8) {
                    print("🔍 Gemini API Response: \(jsonString)")
                }
                
                // Check for API error payload
                if let errorJson = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let error = errorJson["error"] as? [String: Any],
                   let message = error["message"] as? String {
                    let errorMsg = NSError(domain: "GeminiAPI", code: (error["code"] as? Int) ?? -1, userInfo: [NSLocalizedDescriptionKey: "Gemini Error: \(message)"])
                    completion(.failure(errorMsg))
                    return
                }
                
                do {
                    let response = try JSONDecoder().decode(ResponseBody.self, from: data)
                    let text = response.candidates?.first?.content.parts.compactMap { $0.text }.joined(separator: "\n") ?? ""
                    if text.isEmpty {
                        completion(.failure(GeminiError.invalidResponse))
                    } else {
                        completion(.success(text))
                    }
                } catch {
                    print("❌ Gemini Decode Error: \(error)")
                    completion(.failure(GeminiError.invalidResponse))
                }
            }.resume()
        }
    }

    // MARK: - Image + text chat
    // Note: Image+text currently uses Google Gemini. OpenRouter image input is not wired here.
    func sendMessageWithImage(_ prompt: String, image: UIImage, completion: @escaping (Result<String, Error>) -> Void) {
        let key = APIConfig.googleGeminiAPIKey
        if key.isEmpty {
            completion(.failure(GeminiError.apiKeyMissing))
            return
        }

        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            completion(.failure(GeminiError.invalidResponse))
            return
        }
        let base64Image = imageData.base64EncodedString()

        var request = URLRequest(url: URL(string: API.googleVisionURL.absoluteString + "?key=\(key)")!)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        // Inject ElderEase style into the text part
        let combinedPrompt = styleInstruction + "\n\n" + prompt
        let body = RequestBody(contents: [
            .init(role: "user", parts: [
                .init(text: combinedPrompt, inlineData: nil),
                .init(text: nil, inlineData: .init(mimeType: "image/jpeg", data: base64Image))
            ])
        ])

        do { 
            request.httpBody = try JSONEncoder().encode(body)
        } catch {
            completion(.failure(error))
            return
        }

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error { 
                completion(.failure(error))
                return 
            }
            
            guard let data = data else { 
                completion(.failure(GeminiError.invalidResponse))
                return 
            }
            
            // Log response for debugging
            if let jsonString = String(data: data, encoding: .utf8) {
                print("🔍 Gemini Vision API Response: \(jsonString)")
            }
            
            // Check for API error payload
            if let errorJson = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let error = errorJson["error"] as? [String: Any],
               let message = error["message"] as? String {
                let errorMsg = NSError(domain: "GeminiAPI", code: (error["code"] as? Int) ?? -1, userInfo: [NSLocalizedDescriptionKey: "Gemini Error: \(message)"])
                completion(.failure(errorMsg))
                return
            }
            
            do {
                let response = try JSONDecoder().decode(ResponseBody.self, from: data)
                let text = response.candidates?.first?.content.parts.compactMap { $0.text }.joined(separator: "\n") ?? ""
                if text.isEmpty {
                    completion(.failure(GeminiError.invalidResponse))
                } else {
                    completion(.success(text))
                }
            } catch {
                print("❌ Gemini Vision Decode Error: \(error)")
                completion(.failure(GeminiError.invalidResponse))
            }
        }.resume()
    }
}
