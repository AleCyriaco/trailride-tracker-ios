import Foundation

struct RideDetail {
    var ride: Ride
    let trackPoints: [TrackPoint]
    let stops: [StopRecord]
    let weatherSnapshots: [WeatherSnapshot]
    let sensorSamples: [SensorSample]
    let healthSummary: HealthSummary?
    let healthSamples: [HealthSample]
}
