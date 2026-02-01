//
//  HealthKitManager.swift
//  Achtsam Body Scan
//
//  Created by Christopher on 13.12.25.
//

import Foundation
import HealthKit
import Combine

class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()
    private let healthStore = HKHealthStore()

    private init() {}

    func requestPermission(completion: @escaping (Bool) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            completion(false)
            return
        }

        let mindfulType = HKObjectType.categoryType(forIdentifier: .mindfulSession)!
        let typesToShare: Set = [mindfulType]

        healthStore.requestAuthorization(toShare: typesToShare, read: []) { success, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("HealthKit authorization error: \(error)")
                }
                completion(success)
            }
        }
    }

    func saveMindfulSession(startDate: Date, duration: TimeInterval, completion: @escaping (Bool) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            completion(false)
            return
        }

        let mindfulType = HKObjectType.categoryType(forIdentifier: .mindfulSession)!
        let endDate = startDate.addingTimeInterval(duration)

        let mindfulSample = HKCategorySample(
            type: mindfulType,
            value: HKCategoryValue.notApplicable.rawValue,
            start: startDate,
            end: endDate
        )

        healthStore.save(mindfulSample) { success, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Failed to save mindful session: \(error)")
                }
                completion(success)
            }
        }
    }

    func checkAuthorizationStatus(completion: @escaping (Bool) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            completion(false)
            return
        }

        let mindfulType = HKObjectType.categoryType(forIdentifier: .mindfulSession)!

        let status = healthStore.authorizationStatus(for: mindfulType)
        completion(status == .sharingAuthorized)
    }
}
