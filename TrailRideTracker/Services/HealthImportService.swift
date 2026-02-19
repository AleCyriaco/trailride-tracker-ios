import Foundation
import HealthKit

final class HealthImportService {
    private let healthStore = HKHealthStore()
    private static let maxHrAssumption: Double = 190

    // MARK: - Permissions

    func requestAuthorization() async -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else { return false }

        let readTypes: Set<HKObjectType> = [
            HKQuantityType(.heartRate),
            HKQuantityType(.activeEnergyBurned),
            HKObjectType.workoutType()
        ]

        do {
            try await healthStore.requestAuthorization(toShare: [], read: readTypes)
            return true
        } catch {
            return false
        }
    }

    // MARK: - Live Polling

    func queryLiveHeartRate(from start: Date, to end: Date) async -> Double? {
        let hrType = HKQuantityType(.heartRate)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: hrType,
                predicate: predicate,
                limit: 1,
                sortDescriptors: [sortDescriptor]
            ) { _, samples, _ in
                guard let sample = samples?.first as? HKQuantitySample else {
                    continuation.resume(returning: nil)
                    return
                }
                let bpm = sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
                continuation.resume(returning: bpm)
            }
            healthStore.execute(query)
        }
    }

    func queryCalories(from start: Date, to end: Date) async -> Double {
        let calType = HKQuantityType(.activeEnergyBurned)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: calType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, result, _ in
                let kcal = result?.sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0
                continuation.resume(returning: kcal)
            }
            healthStore.execute(query)
        }
    }

    // MARK: - Full Import for Completed Ride

    func importForRide(start: Date, end: Date) async -> (HealthSummary, [HealthSample])? {
        guard HKHealthStore.isHealthDataAvailable() else { return nil }

        let hrType = HKQuantityType(.heartRate)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)

        let hrSamples: [HKQuantitySample] = await withCheckedContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: hrType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sortDescriptor]
            ) { _, samples, _ in
                continuation.resume(returning: (samples as? [HKQuantitySample]) ?? [])
            }
            healthStore.execute(query)
        }

        guard !hrSamples.isEmpty else { return nil }

        let bpmUnit = HKUnit.count().unitDivided(by: .minute())
        let bpmValues = hrSamples.map { $0.quantity.doubleValue(for: bpmUnit) }
        let avgHr = bpmValues.reduce(0, +) / Double(bpmValues.count)
        let maxHr = bpmValues.max() ?? 0

        // Calories
        let calories = await queryCalories(from: start, to: end)

        // Zone calculation
        let zones = calculateZones(bpmValues: bpmValues, samples: hrSamples)

        let summary = HealthSummary(
            id: nil,
            rideId: 0, // Will be set by caller
            dataSource: "Apple Health",
            avgHr: avgHr,
            maxHr: maxHr,
            calories: calories,
            zoneZ1Sec: zones.z1,
            zoneZ2Sec: zones.z2,
            zoneZ3Sec: zones.z3,
            zoneZ4Sec: zones.z4,
            zoneZ5Sec: zones.z5
        )

        // Downsample HR to ~10s intervals
        var healthSamples: [HealthSample] = []
        var lastSampleTs: Date?
        for sample in hrSamples {
            if let last = lastSampleTs, sample.startDate.timeIntervalSince(last) < 10 {
                continue
            }
            lastSampleTs = sample.startDate
            healthSamples.append(HealthSample(
                id: nil,
                rideId: 0,
                ts: Int64(sample.startDate.timeIntervalSince1970 * 1000),
                sampleType: "hr",
                value: sample.quantity.doubleValue(for: bpmUnit),
                unit: "bpm",
                source: "Apple Health"
            ))
        }

        return (summary, healthSamples)
    }

    // MARK: - Zone Calculation

    private func calculateZones(
        bpmValues: [Double],
        samples: [HKQuantitySample]
    ) -> (z1: Int, z2: Int, z3: Int, z4: Int, z5: Int) {
        let maxHr = Self.maxHrAssumption
        var z1 = 0, z2 = 0, z3 = 0, z4 = 0, z5 = 0

        for i in 0..<bpmValues.count {
            let bpm = bpmValues[i]
            let ratio = bpm / maxHr
            let duration: Int
            if i + 1 < samples.count {
                duration = max(1, Int(samples[i + 1].startDate.timeIntervalSince(samples[i].startDate)))
            } else {
                duration = 1
            }

            switch ratio {
            case ..<0.6:       z1 += duration
            case 0.6..<0.7:    z2 += duration
            case 0.7..<0.8:    z3 += duration
            case 0.8..<0.9:    z4 += duration
            default:           z5 += duration
            }
        }

        return (z1, z2, z3, z4, z5)
    }
}
