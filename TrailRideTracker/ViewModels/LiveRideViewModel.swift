import Foundation
import SwiftUI
import MapKit
import Combine

@Observable
final class LiveRideViewModel {
    // MARK: - State

    var trailName: String = ""
    var isTracking: Bool = false
    var isPaused: Bool = false
    var metrics = RideMetrics()
    var route: [CLLocationCoordinate2D] = []
    var mapCameraPosition: MapCameraPosition = .userLocation(fallback: .automatic)
    var currentRideId: Int64?

    // MARK: - Dependencies

    private var deps: AppDependencies
    private var cancellables = Set<AnyCancellable>()

    init(deps: AppDependencies) {
        self.deps = deps
        observeTracking()
    }

    // MARK: - Actions

    func start() {
        // Use datetime as default name if user left it empty
        if trailName.trimmingCharacters(in: .whitespaces).isEmpty {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH:mm"
            trailName = "Ride \(formatter.string(from: Date()))"
        }

        Task { @MainActor in
            do {
                let ride = try deps.repository.createRide(trailName: trailName)
                currentRideId = ride.id
                deps.trackingService.startTracking(rideId: ride.id!)
                isTracking = true
                isPaused = false

                // Register track point callback
                deps.trackingService.onNewTrackPoint = { [weak self] point in
                    Task {
                        try? self?.deps.repository.insertTrackPoint(point)
                    }
                }
                deps.trackingService.onStopDetected = { [weak self] stop in
                    Task {
                        try? self?.deps.repository.insertStop(stop)
                    }
                }
                deps.trackingService.onStopEnded = { [weak self] stop in
                    Task {
                        try? self?.deps.repository.updateStop(stop)
                    }
                }

                // Fetch weather at start
                if let loc = deps.trackingService.metrics.currentLat != 0
                    ? (deps.trackingService.metrics.currentLat, deps.trackingService.metrics.currentLon)
                    : nil {
                    let weather = await deps.weatherService.fetchCurrent(lat: loc.0, lon: loc.1)
                    let snapshot = WeatherSnapshot(
                        id: nil,
                        rideId: ride.id!,
                        ts: Int64(Date().timeIntervalSince1970 * 1000),
                        temperatureC: weather.temperatureC,
                        windspeedKmh: weather.windspeedKmh,
                        weatherCode: weather.weatherCode,
                        source: weather.source
                    )
                    try? deps.repository.insertWeatherSnapshot(snapshot)
                }
            } catch {
                // Handle error silently
            }
        }
    }

    func pause() {
        deps.trackingService.pauseTracking()
        isPaused = true
    }

    func resume() {
        deps.trackingService.resumeTracking()
        isPaused = false
    }

    func stop() {
        deps.trackingService.stopTracking()
        isTracking = false
        isPaused = false

        guard let rideId = currentRideId else { return }

        Task { @MainActor in
            // Fetch weather at end
            let lat = metrics.currentLat
            let lon = metrics.currentLon
            if lat != 0 {
                let weather = await deps.weatherService.fetchCurrent(lat: lat, lon: lon)
                let snapshot = WeatherSnapshot(
                    id: nil,
                    rideId: rideId,
                    ts: Int64(Date().timeIntervalSince1970 * 1000),
                    temperatureC: weather.temperatureC,
                    windspeedKmh: weather.windspeedKmh,
                    weatherCode: weather.weatherCode,
                    source: weather.source
                )
                try? deps.repository.insertWeatherSnapshot(snapshot)
            }

            // Update ride record
            if var ride = try? deps.repository.fetchRide(id: rideId) {
                ride.endTs = Int64(Date().timeIntervalSince1970 * 1000)
                ride.status = .completed
                ride.distanceMeters = metrics.distanceMeters
                ride.totalTimeSec = metrics.totalTimeSec
                ride.movingTimeSec = metrics.movingTimeSec
                ride.stoppedTimeSec = metrics.stoppedTimeSec
                ride.avgSpeedMps = metrics.avgSpeedMps
                ride.maxSpeedMps = metrics.maxSpeedMps
                ride.elevationGainMeters = metrics.elevationGainMeters
                ride.elevationLossMeters = metrics.elevationLossMeters
                try? deps.repository.updateRide(ride)
            }

            currentRideId = nil
            trailName = ""
        }
    }

    // MARK: - Observe

    private func observeTracking() {
        deps.trackingService.$metrics
            .receive(on: DispatchQueue.main)
            .sink { [weak self] m in
                self?.metrics = m
            }
            .store(in: &cancellables)

        deps.trackingService.$trackPoints
            .receive(on: DispatchQueue.main)
            .sink { [weak self] pts in
                self?.route = pts
            }
            .store(in: &cancellables)
    }
}
