//
//  GoogleCloudVisionService.swift
//  GoldPal
//
//  Created on 12/5/25.
//

import Foundation
import UIKit
import os.log

// MARK: - Constants

private let logger = Logger(subsystem: "com.yourapp.GoldPal", category: "VisionAPI")

// MARK: - Models

struct VisionAnalysisResult {
    let title: String
    let summary: String
    let category: String
    let isUrgent: Bool
    let riskLevel: String // "safe", "risk", "extreme"
    let detailedAnalysis: String
    let keyVisualOverview: String
    let timestamp: Date
    
    init(title: String, summary: String, category: String, isUrgent: Bool, riskLevel: String, detailedAnalysis: String, keyVisualOverview: String) {
        self.title = title
        self.summary = summary
        self.category = category
        self.isUrgent = isUrgent
        self.riskLevel = riskLevel
        self.detailedAnalysis = detailedAnalysis
        self.keyVisualOverview = keyVisualOverview
        self.timestamp = Date()
    }
}
// ... (Lines 38-346 remain unchanged - handled by context matching or separate chunk, but here I'm replacing the init/struct and the generate call in parseVisionResponse)

// Note: I need to target the struct definition and the `parseVisionResponse` return. Since they are far apart, I should use `multi_replace`.
// But first, let me just update the Struct.


// MARK: - Service Errors

enum VisionAPIError: LocalizedError {
    case invalidAPIKey
    case invalidImage
    case networkError(Error)
    case invalidResponse
    case rateLimitExceeded
    case insufficientQuota
    case invalidRequest(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidAPIKey:
            return "Invalid or missing API key. Please check your configuration."
        case .invalidImage:
            return "The provided image is invalid or could not be processed."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Received an invalid response from the server."
        case .rateLimitExceeded:
            return "API rate limit exceeded. Please try again later."
        case .insufficientQuota:
            return "API quota exceeded. Please check your Google Cloud account."
        case .invalidRequest(let message):
            return "Invalid request: \(message)"
        }
    }
}

// MARK: - Google Cloud Vision Service

class GoogleCloudVisionService {
    
    // MARK: - Shared Instance
    
    static let shared = GoogleCloudVisionService()
    private let urlSession: URLSession
    private let maxRetryCount = 2
    private let timeoutInterval: TimeInterval = 30.0
    
    // MARK: - Initialization
    
    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = timeoutInterval
        config.timeoutIntervalForResource = timeoutInterval * 2
        self.urlSession = URLSession(configuration: config)
    }
    
    // MARK: - Public API
    
    /// Analyzes an image using Google Cloud Vision API
    /// - Parameters:
    ///   - image: The image to analyze
    ///   - retryCount: Number of retry attempts remaining
    ///   - completion: Completion handler with result
    func analyzeImage(_ image: UIImage,
                     retryCount: Int = 0,
                     completion: @escaping (Result<VisionAnalysisResult, Error>) -> Void) {
        
        // Input validation
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            completion(.failure(VisionAPIError.invalidImage))
            return
        }
        
        let apiKey = APIConfig.googleCloudVisionAPIKey
        guard !apiKey.isEmpty else {
            completion(.failure(VisionAPIError.invalidAPIKey))
            return
        }
        
        // Log the analysis request
        logger.info("Starting image analysis (size: \(imageData.count) bytes)")
        
        // Create request
        let urlString = "\(APIConfig.googleCloudVisionAPIURL)?key=\(apiKey)"
        guard let url = URL(string: urlString) else {
            completion(.failure(VisionAPIError.invalidRequest("Invalid API URL")))
            return
        }
        
        // Prepare request body
        let base64Image = imageData.base64EncodedString()
        let requestBody: [String: Any] = [
            "requests": [[
                "image": ["content": base64Image],
                "features": [
                    ["type": "TEXT_DETECTION", "maxResults": 10],
                    ["type": "LABEL_DETECTION", "maxResults": 10],
                    ["type": "OBJECT_LOCALIZATION", "maxResults": 10],
                    ["type": "SAFE_SEARCH_DETECTION"],
                    ["type": "WEB_DETECTION", "maxResults": 5],
                    ["type": "DOCUMENT_TEXT_DETECTION"]
                ]
            ]]
        ]
        
        // Create and configure the request
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody, options: [])
        } catch {
            logger.error("Failed to serialize request body: \(error.localizedDescription)")
            completion(.failure(error))
            return
        }
        
        // Make the network request
        let task = urlSession.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            
            // Handle network errors
            if let error = error {
                self.handleNetworkError(error, image: image, retryCount: retryCount, completion: completion)
                return
            }
            
            // Validate response
            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.failure(VisionAPIError.invalidResponse))
                return
            }
            
            // Check for rate limiting or quota issues
            if httpResponse.statusCode == 429 {
                self.handleRateLimitError(retryCount: retryCount, image: image, completion: completion)
                return
            } else if httpResponse.statusCode == 403 {
                completion(.failure(VisionAPIError.insufficientQuota))
                return
            }
            
            // Validate data
            guard let data = data else {
                completion(.failure(VisionAPIError.invalidResponse))
                return
            }
            
            // Parse response
            do {
                // Log response size for debugging
                logger.debug("Received response: \(data.count) bytes")
                
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let responses = json["responses"] as? [[String: Any]],
                   let firstResponse = responses.first {
                    
                    // Process successful response
                    let result = self.parseVisionResponse(firstResponse, image: image)
                    logger.info("Successfully analyzed image. Category: \(result.category), Urgent: \(result.isUrgent)")
                    DispatchQueue.main.async {
                        completion(.success(result))
                    }
                    
                } else if let errorInfo = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                          let error = errorInfo["error"] as? [String: Any],
                          let message = error["message"] as? String {
                    
                    logger.error("API Error: \(message)")
                    
                    // Special handling for specific error cases
                    let error: Error
                    if message.lowercased().contains("quota") {
                        error = VisionAPIError.insufficientQuota
                    } else if message.lowercased().contains("invalid api key") {
                        error = VisionAPIError.invalidAPIKey
                    } else {
                        error = VisionAPIError.invalidRequest(message)
                    }
                    
                    DispatchQueue.main.async {
                        completion(.failure(error))
                    }
                } else {
                    throw VisionAPIError.invalidResponse
                }
                
            } catch {
                logger.error("Failed to parse response: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
        
        task.resume()
    }
    
    // MARK: - Private Helper Methods
    
    private func handleNetworkError(_ error: Error, 
                                  image: UIImage, 
                                  retryCount: Int, 
                                  completion: @escaping (Result<VisionAnalysisResult, Error>) -> Void) {
        logger.error("Network error: \(error.localizedDescription)")
        
        // Check if we should retry
        if retryCount < self.maxRetryCount {
            let delay = pow(2.0, Double(retryCount)) // Exponential backoff
            logger.info("Retrying request (attempt \(retryCount + 1)/\(self.maxRetryCount)) after \(delay) seconds")
            
            DispatchQueue.global().asyncAfter(deadline: .now() + delay) { [weak self] in
                self?.analyzeImage(image, retryCount: retryCount + 1, completion: completion)
            }
        } else {
            // If we've exhausted retries, return the error
            DispatchQueue.main.async {
                completion(.failure(VisionAPIError.networkError(error)))
            }
        }
    }
    
    private func handleRateLimitError(retryCount: Int, 
                                    image: UIImage, 
                                    completion: @escaping (Result<VisionAnalysisResult, Error>) -> Void) {
        logger.warning("Rate limit exceeded")
        
        if retryCount < self.maxRetryCount {
            // Use exponential backoff with jitter
            let baseDelay = min(pow(2.0, Double(retryCount)) + Double.random(in: 0...1), 10.0)
            logger.info("Retrying after rate limit (attempt \(retryCount + 1)/\(self.maxRetryCount))")
            
            DispatchQueue.global().asyncAfter(deadline: .now() + baseDelay) { [weak self] in
                self?.analyzeImage(image, retryCount: retryCount + 1, completion: completion)
            }
        } else {
            DispatchQueue.main.async {
                completion(.failure(VisionAPIError.rateLimitExceeded))
            }
        }
    }
    
    // MARK: - Response Parsing
    
    private func parseVisionResponse(_ response: [String: Any], image: UIImage) -> VisionAnalysisResult {
        var detectedObjects: [String] = []
        var detectedText: String = ""
        var labels: [String] = []
        var isUrgent = false
        var fraudIndicators: [String] = []
        
        // Parse label annotations (objects and concepts)
        if let labelAnnotations = response["labelAnnotations"] as? [[String: Any]] {
            for label in labelAnnotations {
                if let description = label["description"] as? String,
                   let score = label["score"] as? Double,
                   score > 0.5 { // Only include high confidence labels
                    labels.append(description)
                }
            }
        }
        
        // Parse text annotations
        if let textAnnotations = response["textAnnotations"] as? [[String: Any]],
           let firstText = textAnnotations.first,
           let description = firstText["description"] as? String {
            detectedText = description
        }
        
        // Parse object localization
        if let localizedObjects = response["localizedObjectAnnotations"] as? [[String: Any]] {
            for obj in localizedObjects {
                if let name = obj["name"] as? String,
                   let score = obj["score"] as? Double, score > 0.7 { // Filter by confidence
                    detectedObjects.append(name)
                }
            }
        }
        
        // Check for inappropriate content
        if let safeSearch = response["safeSearchAnnotation"] as? [String: Any] {
            let flags = [
                ("adult", "inappropriate content"),
                ("violence", "violent content"),
                ("medical", "medical content"),
                ("spoof", "spoofed content")
            ]
            
            for (flag, description) in flags {
                if let value = safeSearch[flag] as? String,
                   value == "VERY_LIKELY" || value == "LIKELY" {
                    fraudIndicators.append("Potentially \(description) detected")
                    isUrgent = true
                }
            }
        }
        
        // Check for scam/fraud indicators in text
        let fraudKeywords = [
            "urgent", "verify", "account", "suspended",
            "click here", "prize", "winner", "claim",
            "pay now", "overdue", "verify your identity",
            "password", "login", "bank account", "social security",
            "IRS", "tax", "lottery", "free", "gift card"
        ]
        
        let textLower = detectedText.lowercased()
        for keyword in fraudKeywords where textLower.contains(keyword) {
            fraudIndicators.append("Suspicious keyword: \(keyword)")
            isUrgent = true
        }
        
        // Determine category based on content
        let category: String
        if !detectedText.isEmpty {
            if detectedText.contains("@") || detectedText.contains("http") {
                category = "Email/Message"
            } else if detectedText.count > 100 {
                category = "Document"
            } else {
                category = "Text"
            }
        } else if !detectedObjects.isEmpty {
            category = "Objects"
        } else if !labels.isEmpty {
            category = labels.first?.capitalized ?? "Image"
        } else {
            category = "Image Analysis"
        }
        
        // Determine Risk Level
        var riskLevel = "safe"
        if isUrgent {
            // Check for extreme risk keywords
            let extremeKeywords = ["password", "credential", "verify", "suspended", "irs", "social security", "credit card", "bank"]
            let hasExtremeKeywords = extremeKeywords.contains { detectedText.lowercased().contains($0) }
            
            if hasExtremeKeywords {
                riskLevel = "extreme"
            } else {
                riskLevel = "risk"
            }
        }
        
        // Generate result
        return VisionAnalysisResult(
            title: generateTitle(isUrgent: isUrgent, 
                               hasFraudIndicators: !fraudIndicators.isEmpty,
                               detectedText: detectedText,
                               detectedObjects: detectedObjects,
                               labels: labels),
            summary: generateSummary(isUrgent: isUrgent,
                                  fraudIndicators: fraudIndicators,
                                  detectedText: detectedText,
                                  detectedObjects: detectedObjects),
            category: category,
            isUrgent: isUrgent,
            riskLevel: riskLevel,
            detailedAnalysis: generateDetailedAnalysis(detectedText: detectedText,
                                                    detectedObjects: detectedObjects,
                                                    labels: labels,
                                                    fraudIndicators: fraudIndicators),
            keyVisualOverview: generateKeyVisualOverview(detectedObjects: detectedObjects,
                                                      detectedText: detectedText,
                                                      labels: labels)
        )
    }
    
    // MARK: - Content Generation Helpers
    
    private func generateTitle(isUrgent: Bool, 
                             hasFraudIndicators: Bool,
                             detectedText: String,
                             detectedObjects: [String],
                             labels: [String]) -> String {
        if isUrgent && hasFraudIndicators {
            return "Be Careful"
        } else if !detectedText.isEmpty {
            return "Read Document"
        } else if let firstObject = detectedObjects.first {
            return "Found a \(firstObject.capitalized)"
        } else if let firstLabel = labels.first {
            return "Found a \(firstLabel.capitalized)"
        }
        return "Analysis Ready"
    }
    
    private func generateSummary(isUrgent: Bool,
                               fraudIndicators: [String],
                               detectedText: String,
                               detectedObjects: [String]) -> String {
        var summaryParts: [String] = []
        
        if isUrgent { summaryParts.append("Please be careful with this.") }
        if !fraudIndicators.isEmpty { summaryParts.append("It might be unsafe.") }
        
        if !detectedText.isEmpty {
            summaryParts.append("This image has text.")
        }
        
        if !detectedObjects.isEmpty {
            let objectsList = detectedObjects.prefix(3).joined(separator: ", ")
            summaryParts.append("I see: \(objectsList).")
        }
        
        return summaryParts.isEmpty ? "I finished looking at the image." : summaryParts.joined(separator: " ")
    }
    
    private func generateDetailedAnalysis(detectedText: String,
                                        detectedObjects: [String],
                                        labels: [String],
                                        fraudIndicators: [String]) -> String {
        var analysisParts: [String] = []
        
        if !detectedText.isEmpty {
            analysisParts.append("I found some text here:\n\n\"\(detectedText.prefix(500))\(detectedText.count > 500 ? "..." : "")\"")
        }
        
        if !detectedObjects.isEmpty {
            let objects = detectedObjects.joined(separator: ", ")
            analysisParts.append("I can see these things: \(objects).")
        }
        
        if !labels.isEmpty {
            let labelText = labels.prefix(5).joined(separator: ", ")
            analysisParts.append("It looks like: \(labelText).")
        }
        
        if !fraudIndicators.isEmpty {
            analysisParts.append("Please be careful. \(fraudIndicators.joined(separator: ". "))")
        }
        
        return analysisParts.isEmpty 
            ? "I could not find anything specific in this image." 
            : analysisParts.joined(separator: "\n\n")
    }
    
    private func generateKeyVisualOverview(detectedObjects: [String],
                                         detectedText: String,
                                         labels: [String]) -> String {
        var overviewParts: [String] = []
        
        if !detectedObjects.isEmpty {
             overviewParts.append("• I see \(detectedObjects.count) things here.")
        }
        
        if !detectedText.isEmpty {
            overviewParts.append("• There is some written text.")
        }
        
        if !labels.isEmpty {
            let topLabel = labels.first ?? "something"
            overviewParts.append("• It looks like \(topLabel).")
        }
        
        return overviewParts.isEmpty 
            ? "Analysis complete." 
            : overviewParts.joined(separator: "\n")
    }
}

