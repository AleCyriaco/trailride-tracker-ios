import Foundation
import GRDB

final class AppDatabase {
    let writer: any DatabaseWriter

    init(_ writer: any DatabaseWriter) throws {
        self.writer = writer
        try migrator.migrate(writer)
    }

    private var migrator: DatabaseMigrator {
        var migrator = DatabaseMigrator()

        #if DEBUG
        migrator.eraseDatabaseOnSchemaChange = true
        #endif

        migrator.registerMigration("v1") { db in
            // rides
            try db.create(table: "rides") { t in
                t.autoIncrementedPrimaryKey("id")
                t.column("trailName", .text).notNull()
                t.column("startTs", .integer).notNull()
                t.column("endTs", .integer)
                t.column("status", .text).defaults(to: "in_progress")
                t.column("distanceMeters", .double).defaults(to: 0)
                t.column("totalTimeSec", .integer).defaults(to: 0)
                t.column("movingTimeSec", .integer).defaults(to: 0)
                t.column("stoppedTimeSec", .integer).defaults(to: 0)
                t.column("avgSpeedMps", .double).defaults(to: 0)
                t.column("maxSpeedMps", .double).defaults(to: 0)
                t.column("elevationGainMeters", .double).defaults(to: 0)
                t.column("elevationLossMeters", .double).defaults(to: 0)
                t.column("notes", .text)
            }

            // trackPoints
            try db.create(table: "trackPoints") { t in
                t.autoIncrementedPrimaryKey("id")
                t.column("rideId", .integer).notNull()
                    .references("rides", onDelete: .cascade)
                t.column("ts", .integer).notNull()
                t.column("lat", .double).notNull()
                t.column("lon", .double).notNull()
                t.column("altitude", .double)
                t.column("accuracy", .double)
                t.column("speed", .double)
                t.column("segmentDistance", .double).defaults(to: 0)
            }
            try db.create(
                index: "idx_trackPoints_rideTs",
                on: "trackPoints",
                columns: ["rideId", "ts"]
            )

            // stops
            try db.create(table: "stops") { t in
                t.autoIncrementedPrimaryKey("id")
                t.column("rideId", .integer).notNull()
                    .references("rides", onDelete: .cascade)
                t.column("startTs", .integer).notNull()
                t.column("endTs", .integer)
                t.column("lat", .double)
                t.column("lon", .double)
            }

            // weatherSnapshots
            try db.create(table: "weatherSnapshots") { t in
                t.autoIncrementedPrimaryKey("id")
                t.column("rideId", .integer).notNull()
                    .references("rides", onDelete: .cascade)
                t.column("ts", .integer).notNull()
                t.column("temperatureC", .double)
                t.column("windspeedKmh", .double)
                t.column("weatherCode", .integer).defaults(to: 0)
                t.column("source", .text).defaults(to: "open-meteo")
            }

            // sensorDevices
            try db.create(table: "sensorDevices") { t in
                t.autoIncrementedPrimaryKey("id")
                t.column("deviceId", .text).notNull().unique()
                t.column("name", .text)
                t.column("sensorType", .text)
                t.column("lastSeenTs", .integer).notNull()
            }

            // sensorSamples
            try db.create(table: "sensorSamples") { t in
                t.autoIncrementedPrimaryKey("id")
                t.column("rideId", .integer).notNull()
                    .references("rides", onDelete: .cascade)
                t.column("ts", .integer).notNull()
                t.column("sensorType", .text)
                t.column("value", .double).notNull()
                t.column("unit", .text)
                t.column("deviceId", .text).notNull()
            }
            try db.create(
                index: "idx_sensorSamples_rideTs",
                on: "sensorSamples",
                columns: ["rideId", "ts"]
            )

            // healthSummaries
            try db.create(table: "healthSummaries") { t in
                t.autoIncrementedPrimaryKey("id")
                t.column("rideId", .integer).notNull().unique()
                    .references("rides", onDelete: .cascade)
                t.column("dataSource", .text)
                t.column("avgHr", .double)
                t.column("maxHr", .double)
                t.column("calories", .double)
                t.column("zoneZ1Sec", .integer).defaults(to: 0)
                t.column("zoneZ2Sec", .integer).defaults(to: 0)
                t.column("zoneZ3Sec", .integer).defaults(to: 0)
                t.column("zoneZ4Sec", .integer).defaults(to: 0)
                t.column("zoneZ5Sec", .integer).defaults(to: 0)
            }

            // healthSamples
            try db.create(table: "healthSamples") { t in
                t.autoIncrementedPrimaryKey("id")
                t.column("rideId", .integer).notNull()
                    .references("rides", onDelete: .cascade)
                t.column("ts", .integer).notNull()
                t.column("sampleType", .text)
                t.column("value", .double).notNull()
                t.column("unit", .text)
                t.column("source", .text)
            }
            try db.create(
                index: "idx_healthSamples_rideTs",
                on: "healthSamples",
                columns: ["rideId", "ts"]
            )

            // appSettings
            try db.create(table: "appSettings") { t in
                t.primaryKey("key", .text)
                t.column("value", .text).notNull()
            }
        }

        return migrator
    }

    // MARK: - Factory

    static func makeDefault() throws -> AppDatabase {
        let fileManager = FileManager.default
        let appSupport = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let dbFolder = appSupport.appendingPathComponent("TrailRideTracker", isDirectory: true)
        try fileManager.createDirectory(at: dbFolder, withIntermediateDirectories: true)
        let dbURL = dbFolder.appendingPathComponent("trailride.sqlite")
        let pool = try DatabasePool(path: dbURL.path)
        return try AppDatabase(pool)
    }

    #if DEBUG
    static func makeEmpty() throws -> AppDatabase {
        let queue = try DatabaseQueue()
        return try AppDatabase(queue)
    }
    #endif
}
