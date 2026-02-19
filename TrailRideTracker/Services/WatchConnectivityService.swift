import Foundation
import WatchConnectivity

final class WatchConnectivityService: NSObject, ObservableObject, WCSessionDelegate {

    @Published var isWatchReachable = false
    @Published var isWatchPaired = false
    @Published var receivedMetrics: [String: Any] = [:]

    private var session: WCSession?

    override init() {
        super.init()
        if WCSession.isSupported() {
            session = WCSession.default
            session?.delegate = self
            session?.activate()
        }
    }

    // MARK: - Send ride state to Watch

    func sendRideState(metrics: RideMetrics, isTracking: Bool, isPaused: Bool) {
        guard let session, session.isReachable else { return }

        let message: [String: Any] = [
            "type": "ride_state",
            "is_tracking": isTracking,
            "is_paused": isPaused,
            "distance_meters": metrics.distanceMeters,
            "moving_time_sec": metrics.movingTimeSec,
            "avg_speed_mps": metrics.avgSpeedMps,
            "max_speed_mps": metrics.maxSpeedMps,
            "current_speed_mps": metrics.currentSpeedMps,
            "elevation_gain": metrics.elevationGainMeters,
            "current_altitude": metrics.currentAltitude
        ]

        session.sendMessage(message, replyHandler: nil) { error in
            // Silently fail — watch may be out of range
        }
    }

    func sendCommand(_ command: String) {
        guard let session, session.isReachable else { return }
        session.sendMessage(["type": "command", "command": command], replyHandler: nil)
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async { [weak self] in
            self?.isWatchPaired = session.isPaired
            self?.isWatchReachable = session.isReachable
        }
    }

    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async { [weak self] in
            self?.isWatchReachable = session.isReachable
        }
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        DispatchQueue.main.async { [weak self] in
            self?.receivedMetrics = message
        }
    }
}
