import Foundation
import Combine

struct LiveHealthSnapshot {
    var currentHr: Double = 0
    var avgHr: Double = 0
    var maxHr: Double = 0
    var calories: Double = 0
}

@Observable
final class LiveHealthViewModel {
    var snapshot = LiveHealthSnapshot()
    var isPolling = false

    private var deps: AppDependencies
    private var pollTimer: Timer?
    private var rideStartDate: Date?
    private var hrSamples: [Double] = []

    init(deps: AppDependencies) {
        self.deps = deps
    }

    func startPolling(rideStart: Date) {
        rideStartDate = rideStart
        isPolling = true
        hrSamples = []

        pollTimer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { [weak self] _ in
            self?.poll()
        }
    }

    func stopPolling() {
        isPolling = false
        pollTimer?.invalidate()
        pollTimer = nil
    }

    private func poll() {
        guard let start = rideStartDate else { return }

        Task { @MainActor in
            let result = await deps.healthImportService.queryLiveHeartRate(
                from: start,
                to: Date()
            )
            if let hr = result {
                hrSamples.append(hr)
                snapshot.currentHr = hr
                snapshot.maxHr = hrSamples.max() ?? 0
                snapshot.avgHr = hrSamples.isEmpty ? 0 : hrSamples.reduce(0, +) / Double(hrSamples.count)
            }

            let cal = await deps.healthImportService.queryCalories(
                from: start,
                to: Date()
            )
            snapshot.calories = cal
        }
    }
}
