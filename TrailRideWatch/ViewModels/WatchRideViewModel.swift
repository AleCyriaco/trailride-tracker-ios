import Foundation
import WatchConnectivity
import HealthKit

@Observable
final class WatchRideViewModel: NSObject, WCSessionDelegate {
    // MARK: - State

    var isTracking = false
    var isPaused = false
    var distanceMeters: Double = 0
    var movingTimeSec: Int = 0
    var avgSpeedMps: Double = 0
    var maxSpeedMps: Double = 0
    var currentSpeedMps: Double = 0
    var elevationGain: Double = 0
    var currentAltitude: Double = 0
    var heartRate: Double = 0

    // MARK: - Private

    private var session: WCSession?
    private let healthService = WatchHealthService()

    override init() {
        super.init()
        if WCSession.isSupported() {
            session = WCSession.default
            session?.delegate = self
            session?.activate()
        }
    }

    // MARK: - Commands to iPhone

    func sendCommand(_ command: String) {
        session?.sendMessage(["type": "command", "command": command], replyHandler: nil)
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        // Ready
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        DispatchQueue.main.async { [weak self] in
            self?.handleMessage(message)
        }
    }

    private func handleMessage(_ message: [String: Any]) {
        guard let type = message["type"] as? String else { return }

        switch type {
        case "ride_state":
            isTracking = message["is_tracking"] as? Bool ?? false
            isPaused = message["is_paused"] as? Bool ?? false
            distanceMeters = message["distance_meters"] as? Double ?? 0
            movingTimeSec = message["moving_time_sec"] as? Int ?? 0
            avgSpeedMps = message["avg_speed_mps"] as? Double ?? 0
            maxSpeedMps = message["max_speed_mps"] as? Double ?? 0
            currentSpeedMps = message["current_speed_mps"] as? Double ?? 0
            elevationGain = message["elevation_gain"] as? Double ?? 0
            currentAltitude = message["current_altitude"] as? Double ?? 0

            // Start/stop HR monitoring
            if isTracking && !isPaused {
                healthService.startWorkout { [weak self] hr in
                    DispatchQueue.main.async {
                        self?.heartRate = hr
                    }
                }
            } else if !isTracking {
                healthService.stopWorkout()
            }

        default:
            break
        }
    }
}
