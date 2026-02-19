import Foundation
import CoreLocation
import Combine

// MARK: - Tracking State

struct RideMetrics {
    var distanceMeters: Double = 0
    var movingTimeSec: Int = 0
    var stoppedTimeSec: Int = 0
    var avgSpeedMps: Double = 0
    var maxSpeedMps: Double = 0
    var currentSpeedMps: Double = 0
    var elevationGainMeters: Double = 0
    var elevationLossMeters: Double = 0
    var currentAltitude: Double = 0
    var currentLat: Double = 0
    var currentLon: Double = 0

    var totalTimeSec: Int { movingTimeSec + stoppedTimeSec }
}

enum TrackingState {
    case idle
    case tracking
    case paused
}

// MARK: - Tracking Service

final class TrackingService: NSObject, ObservableObject, CLLocationManagerDelegate {

    // MARK: - Constants

    private static let maxAcceptedAccuracy: Double = 30       // meters
    private static let maxSegmentJump: Double = 80            // meters in <2s
    private static let elevationNoiseThreshold: Double = 2.0  // meters
    private static let movingSpeedThreshold: Double = 1.0     // m/s (3.6 km/h)
    private static let autoStopDelay: Int = 15                // seconds

    // MARK: - Published

    @Published private(set) var state: TrackingState = .idle
    @Published private(set) var metrics = RideMetrics()
    @Published private(set) var trackPoints: [CLLocationCoordinate2D] = []

    // MARK: - Callbacks

    var onNewTrackPoint: ((TrackPoint) -> Void)?
    var onStopDetected: ((StopRecord) -> Void)?
    var onStopEnded: ((StopRecord) -> Void)?

    // MARK: - Private

    private let locationManager = CLLocationManager()
    private var rideId: Int64 = 0
    private var lastAccepted: CLLocation?
    private var lastAcceptedTs: Date?

    // Metrics accumulator
    private var weightedSpeedSum: Double = 0
    private var weightedSpeedTime: Int = 0

    // Auto-stop detection
    private var slowSinceDate: Date?
    private var currentStop: StopRecord?

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 3
        locationManager.activityType = .fitness
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.showsBackgroundLocationIndicator = true
        locationManager.pausesLocationUpdatesAutomatically = false
    }

    // MARK: - Public API

    func requestPermission() {
        locationManager.requestAlwaysAuthorization()
    }

    func startTracking(rideId: Int64) {
        self.rideId = rideId
        resetAccumulator()
        state = .tracking
        locationManager.startUpdatingLocation()
    }

    func pauseTracking() {
        state = .paused
        locationManager.stopUpdatingLocation()
    }

    func resumeTracking() {
        state = .tracking
        locationManager.startUpdatingLocation()
    }

    func stopTracking() {
        state = .idle
        locationManager.stopUpdatingLocation()
        // Close any open stop
        if var stop = currentStop, stop.endTs == nil {
            stop.endTs = Int64(Date().timeIntervalSince1970 * 1000)
            onStopEnded?(stop)
            currentStop = nil
        }
    }

    // MARK: - CLLocationManagerDelegate

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard state == .tracking else { return }

        for location in locations {
            processLocation(location)
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Silently continue — GPS errors are transient
    }

    // MARK: - GPS Processing

    private func processLocation(_ location: CLLocation) {
        let now = location.timestamp

        // Filter 1: accuracy
        if location.horizontalAccuracy > Self.maxAcceptedAccuracy || location.horizontalAccuracy < 0 {
            return
        }

        if let last = lastAccepted, let lastTs = lastAcceptedTs {
            let dt = now.timeIntervalSince(lastTs)
            guard dt > 0 else { return }

            let segmentDistance = GeoUtils.haversineMeters(
                lat1: last.coordinate.latitude,
                lon1: last.coordinate.longitude,
                lat2: location.coordinate.latitude,
                lon2: location.coordinate.longitude
            )

            // Filter 2: impossible jump
            if segmentDistance > Self.maxSegmentJump && dt <= 2 {
                return
            }

            // Filter 3: hard velocity check (>72 km/h)
            if dt > 0 && segmentDistance / dt > 20 {
                return
            }

            let speed = segmentDistance / dt
            let dtInt = Int(dt)

            // Update metrics
            metrics.currentSpeedMps = speed
            metrics.currentLat = location.coordinate.latitude
            metrics.currentLon = location.coordinate.longitude
            metrics.currentAltitude = location.altitude
            metrics.distanceMeters += segmentDistance

            if speed >= Self.movingSpeedThreshold {
                metrics.movingTimeSec += dtInt
                weightedSpeedSum += speed * dt
                weightedSpeedTime += dtInt
                if speed > metrics.maxSpeedMps {
                    metrics.maxSpeedMps = speed
                }
                // End stop if moving again
                handleMoving(now: now)
            } else {
                metrics.stoppedTimeSec += dtInt
                // Auto-stop detection
                handleSlow(location: location, now: now)
            }

            // Avg speed
            if weightedSpeedTime > 0 {
                metrics.avgSpeedMps = weightedSpeedSum / Double(weightedSpeedTime)
            }

            // Elevation
            if let lastAlt = lastAccepted?.altitude {
                let elevDelta = location.altitude - lastAlt
                if abs(elevDelta) >= Self.elevationNoiseThreshold {
                    if elevDelta > 0 {
                        metrics.elevationGainMeters += elevDelta
                    } else {
                        metrics.elevationLossMeters += abs(elevDelta)
                    }
                }
            }

            // Emit track point
            let point = TrackPoint(
                id: nil,
                rideId: rideId,
                ts: Int64(now.timeIntervalSince1970 * 1000),
                lat: location.coordinate.latitude,
                lon: location.coordinate.longitude,
                altitude: location.altitude,
                accuracy: location.horizontalAccuracy,
                speed: speed,
                segmentDistance: segmentDistance
            )
            onNewTrackPoint?(point)
            trackPoints.append(location.coordinate)

        } else {
            // First point
            metrics.currentLat = location.coordinate.latitude
            metrics.currentLon = location.coordinate.longitude
            metrics.currentAltitude = location.altitude

            let point = TrackPoint(
                id: nil,
                rideId: rideId,
                ts: Int64(now.timeIntervalSince1970 * 1000),
                lat: location.coordinate.latitude,
                lon: location.coordinate.longitude,
                altitude: location.altitude,
                accuracy: location.horizontalAccuracy,
                speed: 0,
                segmentDistance: 0
            )
            onNewTrackPoint?(point)
            trackPoints.append(location.coordinate)
        }

        lastAccepted = location
        lastAcceptedTs = now
    }

    // MARK: - Auto-Stop Detection

    private func handleSlow(location: CLLocation, now: Date) {
        if slowSinceDate == nil {
            slowSinceDate = now
        }
        if let slowSince = slowSinceDate,
           now.timeIntervalSince(slowSince) >= Double(Self.autoStopDelay),
           currentStop == nil {
            let stop = StopRecord(
                id: nil,
                rideId: rideId,
                startTs: Int64(slowSince.timeIntervalSince1970 * 1000),
                endTs: nil,
                lat: location.coordinate.latitude,
                lon: location.coordinate.longitude
            )
            currentStop = stop
            onStopDetected?(stop)
        }
    }

    private func handleMoving(now: Date) {
        slowSinceDate = nil
        if var stop = currentStop {
            stop.endTs = Int64(now.timeIntervalSince1970 * 1000)
            onStopEnded?(stop)
            currentStop = nil
        }
    }

    private func resetAccumulator() {
        metrics = RideMetrics()
        trackPoints = []
        lastAccepted = nil
        lastAcceptedTs = nil
        weightedSpeedSum = 0
        weightedSpeedTime = 0
        slowSinceDate = nil
        currentStop = nil
    }
}
