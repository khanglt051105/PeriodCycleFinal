//
//  CycleDay.swift
//  AuraCycle
//
//  Created by Tấn Khang Lâm on 8/18/25.
//


import Foundation
import SwiftData

// Represents a single day's tracked data.
@Model
final class CycleDay {
    @Attribute(.unique) var date: Date
    
    // ✅ Corrected default value with the full type name
    var periodFlow: PeriodFlow = PeriodFlow.none
    
    var symptoms: [Symptom] = []
    var notes: String?
    // Add other properties like bbt, opkResult, etc.

    init(date: Date) {
        self.date = date
    }
}

// Enum for period flow intensity.
enum PeriodFlow: String, Codable, CaseIterable {
    case none = "None"
    case spotting = "Spotting"
    case light = "Light"
    case medium = "Medium"
    case heavy = "Heavy"
}

// Enum for various trackable symptoms.
enum Symptom: String, Codable, CaseIterable {
    case cramps = "Cramps"
    case headache = "Headache"
    case moody = "Moody"
    case energetic = "Energetic"
    // Add many more...
}
