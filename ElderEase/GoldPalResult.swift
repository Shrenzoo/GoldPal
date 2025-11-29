//  GoldPalResult.swift
//  ElderEase
//
//  Created by Shreyas Pabbathi on 12/6/25.
//

import Foundation

struct GoldPalResult: Codable {
    let labelAnnotations: [LabelAnnotation]?
    let textAnnotations: [TextAnnotation]?
}

struct LabelAnnotation: Codable {
    let mid: String?
    let description: String?
    let score: Double?
    let topicality: Double?
}

struct TextAnnotation: Codable {
    let locale: String?
    let description: String?
}



