//
//  HealthKitManager.swift
//  VitalHue
//

import Foundation
import HealthKit

class HealthKitManager {
    private let healthStore = HKHealthStore()

    func requestAuthorization(completion: @escaping (Bool, Error?) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else { completion(false, nil); return }
        let types: Set<HKObjectType> = [
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.quantityType(forIdentifier: .stepCount)!,
            HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!
        ]
        healthStore.requestAuthorization(toShare: nil, read: types, completion: completion)
    }

    func fetchLatestHeartRate(completion: @escaping (Double?) -> Void) {
        guard let type = HKQuantityType.quantityType(forIdentifier: .heartRate) else { completion(nil); return }
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let q = HKSampleQuery(sampleType: type, predicate: nil, limit: 1, sortDescriptors: [sort]) { _, results, _ in
            let hr = (results?.first as? HKQuantitySample)?
                .quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
            DispatchQueue.main.async { completion(hr) }
        }
        healthStore.execute(q)
    }

    func fetchTodaySteps(completion: @escaping (Double?) -> Void) {
        guard let type = HKQuantityType.quantityType(forIdentifier: .stepCount) else { completion(nil); return }
        let start = Calendar.current.startOfDay(for: Date())
        let pred  = HKQuery.predicateForSamples(withStart: start, end: Date(), options: .strictStartDate)
        let q = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: pred, options: .cumulativeSum) { _, result, _ in
            let steps = result?.sumQuantity()?.doubleValue(for: .count())
            DispatchQueue.main.async { completion(steps) }
        }
        healthStore.execute(q)
    }

    func fetchLastNightSleep(completion: @escaping (Double?) -> Void) {
        guard let type = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { completion(nil); return }
        let cal   = Calendar.current
        let end   = cal.startOfDay(for: Date())
        let start = cal.date(byAdding: .day, value: -1, to: end)!
        let pred  = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        let q = HKSampleQuery(sampleType: type, predicate: pred, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, results, _ in
            let samples = results as? [HKCategorySample] ?? []
            let asleep  = samples.filter {
                $0.value == HKCategoryValueSleepAnalysis.asleep.rawValue     ||
                $0.value == HKCategoryValueSleepAnalysis.asleepCore.rawValue ||
                $0.value == HKCategoryValueSleepAnalysis.asleepDeep.rawValue ||
                $0.value == HKCategoryValueSleepAnalysis.asleepREM.rawValue
            }
            let total = asleep.reduce(0.0) { $0 + $1.endDate.timeIntervalSince($1.startDate) / 3600 }
            DispatchQueue.main.async { completion(total > 0 ? total : nil) }
        }
        healthStore.execute(q)
    }
}
