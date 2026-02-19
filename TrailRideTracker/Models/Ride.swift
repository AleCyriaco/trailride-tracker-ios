import Foundation
import GRDB

struct Ride: Identifiable, Codable, Hashable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "rides"

    var id: Int64?
    var trailName: String
    var startTs: Int64
    var endTs: Int64?
    var status: RideStatus
    var distanceMeters: Double
    var totalTimeSec: Int
    var movingTimeSec: Int
    var stoppedTimeSec: Int
    var avgSpeedMps: Double
    var maxSpeedMps: Double
    var elevationGainMeters: Double
    var elevationLossMeters: Double
    var notes: String?

    enum Columns: String, ColumnExpression {
        case id, trailName, startTs, endTs, status
        case distanceMeters, totalTimeSec, movingTimeSec, stoppedTimeSec
        case avgSpeedMps, maxSpeedMps
        case elevationGainMeters, elevationLossMeters, notes
    }

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}

extension Ride {
    static let trackPoints = hasMany(TrackPoint.self)
    static let stops = hasMany(StopRecord.self)
    static let weatherSnapshots = hasMany(WeatherSnapshot.self)
    static let sensorSamples = hasMany(SensorSample.self)
    static let healthSummary = hasOne(HealthSummary.self)
    static let healthSamples = hasMany(HealthSample.self)

    var trackPoints: QueryInterfaceRequest<TrackPoint> {
        request(for: Ride.trackPoints)
    }

    var stops: QueryInterfaceRequest<StopRecord> {
        request(for: Ride.stops)
    }

    var weatherSnapshots: QueryInterfaceRequest<WeatherSnapshot> {
        request(for: Ride.weatherSnapshots)
    }

    var sensorSamples: QueryInterfaceRequest<SensorSample> {
        request(for: Ride.sensorSamples)
    }

    var healthSummary: QueryInterfaceRequest<HealthSummary> {
        request(for: Ride.healthSummary)
    }

    var healthSamples: QueryInterfaceRequest<HealthSample> {
        request(for: Ride.healthSamples)
    }
}
