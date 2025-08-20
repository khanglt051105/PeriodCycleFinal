//
//  HealthKitManager.swift
//  AuraCycle
//
//  Created by Tấn Khang Lâm on 8/18/25.
//


import Foundation
import HealthKit

class HealthKitManager {
    static let shared = HealthKitManager()
    private let healthStore = HKHealthStore()

    // Define the specific HealthKit data types we want to work with.
    private var readTypes: Set<HKObjectType> {
        return [
            HKObjectType.categoryType(forIdentifier: .menstrualFlow)!,
            HKObjectType.categoryType(forIdentifier: .cervicalMucusQuality)!,
            HKObjectType.quantityType(forIdentifier: .basalBodyTemperature)!
        ]
    }
    
    private var shareTypes: Set<HKSampleType> {
        return [
            HKObjectType.categoryType(forIdentifier: .menstrualFlow)!,
            HKObjectType.categoryType(forIdentifier: .cervicalMucusQuality)!,
            HKObjectType.quantityType(forIdentifier: .basalBodyTemperature)!
        ]
    }

    private init() {}

    // MARK: - Authorization
    
    /// Requests permission from the user to read and write health data.
    func requestAuthorization(completion: @escaping (Bool, Error?) -> Void) {
        // Check if HealthKit is available on the device.
        guard HKHealthStore.isHealthDataAvailable() else {
            completion(false, NSError(domain: "com.auracycle.healthkit", code: 1, userInfo: [NSLocalizedDescriptionKey: "HealthKit is not available on this device."]))
            return
        }
        
        healthStore.requestAuthorization(toShare: shareTypes, read: readTypes) { success, error in
            DispatchQueue.main.async {
                completion(success, error)
            }
        }
    }

    // MARK: - Writing Data

    /// Saves a user's period flow for a specific day to HealthKit.
    func savePeriodFlow(flow: PeriodFlow, for date: Date) {
        guard flow != .none else { return } // Don't save "None" entries.

        let hkFlow: HKCategoryValueVaginalBleeding
        switch flow {
            case .spotting: hkFlow = .light
            case .light: hkFlow = .light
            case .medium: hkFlow = .medium
            case .heavy: hkFlow = .heavy
            case .none: return
        }

        let menstrualFlowType = HKObjectType.categoryType(forIdentifier: .menstrualFlow)!
        let sample = HKCategorySample(
            type: menstrualFlowType,
            value: hkFlow.rawValue,
            start: date,
            end: date
        )
        
        healthStore.save(sample) { success, error in
            if let error = error {
                print("Error saving menstrual flow to HealthKit: \(error.localizedDescription)")
            }
            if success {
                print("Successfully saved period flow for \(date) to HealthKit.")
            }
        }
    }
}
