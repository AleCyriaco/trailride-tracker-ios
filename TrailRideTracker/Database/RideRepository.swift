import Foundation
import GRDB

final class RideRepository {
    private let db: AppDatabase

    init(database: AppDatabase) {
        self.db = database
    }

    // MARK: - Rides

    func createRide(trailName: String) throws -> Ride {
        try db.writer.write { db in
            var ride = Ride(
                id: nil,
                trailName: trailName,
                startTs: Int64(Date().timeIntervalSince1970 * 1000),
                endTs: nil,
                status: .inProgress,
                distanceMeters: 0,
                totalTimeSec: 0,
                movingTimeSec: 0,
                stoppedTimeSec: 0,
                avgSpeedMps: 0,
                maxSpeedMps: 0,
                elevationGainMeters: 0,
                elevationLossMeters: 0,
                notes: nil
            )
            try ride.insert(db)
            ride.id = db.lastInsertedRowID
            return ride
        }
    }

    func updateRide(_ ride: Ride) throws {
        try db.writer.write { db in
            try ride.update(db)
        }
    }

    func deleteRide(id: Int64) throws {
        try db.writer.write { db in
            _ = try Ride.deleteOne(db, id: id)
        }
    }

    func fetchRide(id: Int64) throws -> Ride? {
        try db.writer.read { db in
            try Ride.fetchOne(db, id: id)
        }
    }

    func fetchAllRides() throws -> [Ride] {
        try db.writer.read { db in
            try Ride
                .order(Ride.Columns.startTs.desc)
                .fetchAll(db)
        }
    }

    func fetchCompletedRides() throws -> [Ride] {
        try db.writer.read { db in
            try Ride
                .filter(Ride.Columns.status == RideStatus.completed)
                .order(Ride.Columns.startTs.desc)
                .fetchAll(db)
        }
    }

    func searchRides(query: String) throws -> [Ride] {
        try db.writer.read { db in
            try Ride
                .filter(Ride.Columns.trailName.like("%\(query)%"))
                .order(Ride.Columns.startTs.desc)
                .fetchAll(db)
        }
    }

    func fetchTrailNames() throws -> [String] {
        try db.writer.read { db in
            try String.fetchAll(
                db,
                sql: "SELECT DISTINCT trailName FROM rides ORDER BY trailName"
            )
        }
    }

    // MARK: - Track Points

    func insertTrackPoint(_ point: TrackPoint) throws {
        try db.writer.write { db in
            var p = point
            try p.insert(db)
        }
    }

    func fetchTrackPoints(rideId: Int64) throws -> [TrackPoint] {
        try db.writer.read { db in
            try TrackPoint
                .filter(TrackPoint.Columns.rideId == rideId)
                .order(TrackPoint.Columns.ts.asc)
                .fetchAll(db)
        }
    }

    // MARK: - Stops

    func insertStop(_ stop: StopRecord) throws {
        try db.writer.write { db in
            var s = stop
            try s.insert(db)
        }
    }

    func updateStop(_ stop: StopRecord) throws {
        try db.writer.write { db in
            try stop.update(db)
        }
    }

    func fetchStops(rideId: Int64) throws -> [StopRecord] {
        try db.writer.read { db in
            try StopRecord
                .filter(StopRecord.Columns.rideId == rideId)
                .order(StopRecord.Columns.startTs.asc)
                .fetchAll(db)
        }
    }

    // MARK: - Weather

    func insertWeatherSnapshot(_ snapshot: WeatherSnapshot) throws {
        try db.writer.write { db in
            var s = snapshot
            try s.insert(db)
        }
    }

    func fetchWeatherSnapshots(rideId: Int64) throws -> [WeatherSnapshot] {
        try db.writer.read { db in
            try WeatherSnapshot
                .filter(WeatherSnapshot.Columns.rideId == rideId)
                .order(WeatherSnapshot.Columns.ts.asc)
                .fetchAll(db)
        }
    }

    // MARK: - Sensor Devices

    func upsertSensorDevice(_ device: SensorDevice) throws {
        try db.writer.write { db in
            try device.save(db)
        }
    }

    func fetchSensorDevices() throws -> [SensorDevice] {
        try db.writer.read { db in
            try SensorDevice.fetchAll(db)
        }
    }

    // MARK: - Sensor Samples

    func insertSensorSample(_ sample: SensorSample) throws {
        try db.writer.write { db in
            var s = sample
            try s.insert(db)
        }
    }

    func fetchSensorSamples(rideId: Int64, type: SensorType? = nil) throws -> [SensorSample] {
        try db.writer.read { db in
            var request = SensorSample
                .filter(SensorSample.Columns.rideId == rideId)
            if let type {
                request = request.filter(SensorSample.Columns.sensorType == type)
            }
            return try request
                .order(SensorSample.Columns.ts.asc)
                .fetchAll(db)
        }
    }

    // MARK: - Health Summary

    func upsertHealthSummary(_ summary: HealthSummary) throws {
        try db.writer.write { db in
            try summary.save(db)
        }
    }

    func fetchHealthSummary(rideId: Int64) throws -> HealthSummary? {
        try db.writer.read { db in
            try HealthSummary
                .filter(HealthSummary.Columns.rideId == rideId)
                .fetchOne(db)
        }
    }

    // MARK: - Health Samples

    func insertHealthSamples(_ samples: [HealthSample]) throws {
        try db.writer.write { db in
            for var sample in samples {
                try sample.insert(db)
            }
        }
    }

    func fetchHealthSamples(rideId: Int64, type: String? = nil) throws -> [HealthSample] {
        try db.writer.read { db in
            var request = HealthSample
                .filter(HealthSample.Columns.rideId == rideId)
            if let type {
                request = request.filter(HealthSample.Columns.sampleType == type)
            }
            return try request
                .order(HealthSample.Columns.ts.asc)
                .fetchAll(db)
        }
    }

    // MARK: - App Settings

    func getSetting(key: String) throws -> String? {
        try db.writer.read { db in
            try AppSetting
                .filter(AppSetting.Columns.key == key)
                .fetchOne(db)?
                .value
        }
    }

    func setSetting(key: String, value: String) throws {
        try db.writer.write { db in
            try AppSetting(key: key, value: value).save(db)
        }
    }

    // MARK: - Ride Detail (aggregate)

    func fetchRideDetail(id: Int64) throws -> RideDetail? {
        try db.writer.read { db in
            guard let ride = try Ride.fetchOne(db, id: id) else { return nil }
            let points = try ride.trackPoints.order(TrackPoint.Columns.ts.asc).fetchAll(db)
            let stops = try ride.stops.order(StopRecord.Columns.startTs.asc).fetchAll(db)
            let weather = try ride.weatherSnapshots.order(WeatherSnapshot.Columns.ts.asc).fetchAll(db)
            let sensors = try ride.sensorSamples.order(SensorSample.Columns.ts.asc).fetchAll(db)
            let summary = try ride.healthSummary.fetchOne(db)
            let health = try ride.healthSamples.order(HealthSample.Columns.ts.asc).fetchAll(db)

            return RideDetail(
                ride: ride,
                trackPoints: points,
                stops: stops,
                weatherSnapshots: weather,
                sensorSamples: sensors,
                healthSummary: summary,
                healthSamples: health
            )
        }
    }
}
