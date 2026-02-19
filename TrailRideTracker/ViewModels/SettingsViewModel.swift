import Foundation

@Observable
final class SettingsViewModel {
    var storeHealthSamples: Bool = true
    var maxHr: Int = 190
    var minAccuracy: Double = 30
    var autoStopDelay: Int = 15

    private let deps: AppDependencies

    init(deps: AppDependencies) {
        self.deps = deps
    }

    func load() {
        if let val = try? deps.repository.getSetting(key: "store_health_samples") {
            storeHealthSamples = val == "true"
        }
        if let val = try? deps.repository.getSetting(key: "max_hr"),
           let num = Int(val) {
            maxHr = num
        }
        if let val = try? deps.repository.getSetting(key: "min_accuracy"),
           let num = Double(val) {
            minAccuracy = num
        }
        if let val = try? deps.repository.getSetting(key: "auto_stop_delay"),
           let num = Int(val) {
            autoStopDelay = num
        }
    }

    func save() {
        try? deps.repository.setSetting(key: "store_health_samples", value: storeHealthSamples ? "true" : "false")
        try? deps.repository.setSetting(key: "max_hr", value: "\(maxHr)")
        try? deps.repository.setSetting(key: "min_accuracy", value: "\(minAccuracy)")
        try? deps.repository.setSetting(key: "auto_stop_delay", value: "\(autoStopDelay)")
    }
}
