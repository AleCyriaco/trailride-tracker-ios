import Foundation
import WatchConnectivity

/// Watch-side WCSession wrapper (separate from the phone-side service).
final class WatchConnectivityServiceWatch: NSObject, WCSessionDelegate {
    static let shared = WatchConnectivityServiceWatch()

    private var session: WCSession?

    override init() {
        super.init()
        if WCSession.isSupported() {
            session = WCSession.default
            session?.delegate = self
            session?.activate()
        }
    }

    func sendMessage(_ message: [String: Any]) {
        guard let session, session.isReachable else { return }
        session.sendMessage(message, replyHandler: nil)
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        NotificationCenter.default.post(
            name: .watchDidReceiveMessage,
            object: nil,
            userInfo: message
        )
    }
}

extension Notification.Name {
    static let watchDidReceiveMessage = Notification.Name("watchDidReceiveMessage")
}
