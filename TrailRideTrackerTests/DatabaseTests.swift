import XCTest
import GRDB
@testable import TrailRideTracker

final class DatabaseTests: XCTestCase {
    private var db: AppDatabase!
    private var repo: RideRepository!

    override func setUpWithError() throws {
        db = try AppDatabase.makeEmpty()
        repo = RideRepository(database: db)
    }

    func testCreateAndFetchRide() throws {
        let ride = try repo.createRide(trailName: "Test Trail")
        XCTAssertNotNil(ride.id)
        XCTAssertEqual(ride.trailName, "Test Trail")
        XCTAssertEqual(ride.status, .inProgress)

        let fetched = try repo.fetchRide(id: ride.id!)
        XCTAssertNotNil(fetched)
        XCTAssertEqual(fetched?.trailName, "Test Trail")
    }

    func testUpdateRide() throws {
        var ride = try repo.createRide(trailName: "Update Test")
        ride.status = .completed
        ride.distanceMeters = 5000
        try repo.updateRide(ride)

        let fetched = try repo.fetchRide(id: ride.id!)
        XCTAssertEqual(fetched?.status, .completed)
        XCTAssertEqual(fetched?.distanceMeters, 5000)
    }

    func testDeleteRide() throws {
        let ride = try repo.createRide(trailName: "Delete Test")
        try repo.deleteRide(id: ride.id!)
        let fetched = try repo.fetchRide(id: ride.id!)
        XCTAssertNil(fetched)
    }

    func testFetchCompletedRides() throws {
        var ride1 = try repo.createRide(trailName: "Ride 1")
        ride1.status = .completed
        try repo.updateRide(ride1)

        _ = try repo.createRide(trailName: "Ride 2") // in_progress

        let completed = try repo.fetchCompletedRides()
        XCTAssertEqual(completed.count, 1)
        XCTAssertEqual(completed.first?.trailName, "Ride 1")
    }

    func testSearchRides() throws {
        _ = try repo.createRide(trailName: "Mountain Trail")
        _ = try repo.createRide(trailName: "River Path")

        let results = try repo.searchRides(query: "Mountain")
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.trailName, "Mountain Trail")
    }

    func testInsertAndFetchTrackPoints() throws {
        let ride = try repo.createRide(trailName: "GPS Test")
        let point = TrackPoint(
            id: nil, rideId: ride.id!, ts: 1700000000000,
            lat: 40.0, lon: -74.0, altitude: 100,
            accuracy: 5, speed: 2, segmentDistance: 0
        )
        try repo.insertTrackPoint(point)

        let points = try repo.fetchTrackPoints(rideId: ride.id!)
        XCTAssertEqual(points.count, 1)
        XCTAssertEqual(points.first?.lat, 40.0)
    }

    func testInsertAndFetchWeatherSnapshot() throws {
        let ride = try repo.createRide(trailName: "Weather Test")
        let snap = WeatherSnapshot(
            id: nil, rideId: ride.id!,
            ts: 1700000000000, temperatureC: 22.5,
            windspeedKmh: 15.0, weatherCode: 2, source: "open-meteo"
        )
        try repo.insertWeatherSnapshot(snap)

        let snapshots = try repo.fetchWeatherSnapshots(rideId: ride.id!)
        XCTAssertEqual(snapshots.count, 1)
        XCTAssertEqual(snapshots.first?.temperatureC, 22.5)
    }

    func testAppSettings() throws {
        try repo.setSetting(key: "test_key", value: "test_value")
        let val = try repo.getSetting(key: "test_key")
        XCTAssertEqual(val, "test_value")

        // Update
        try repo.setSetting(key: "test_key", value: "new_value")
        let updated = try repo.getSetting(key: "test_key")
        XCTAssertEqual(updated, "new_value")
    }

    func testCascadeDeleteRemovesTrackPoints() throws {
        let ride = try repo.createRide(trailName: "Cascade Test")
        let point = TrackPoint(
            id: nil, rideId: ride.id!, ts: 1700000000000,
            lat: 40.0, lon: -74.0, altitude: 100,
            accuracy: 5, speed: 2, segmentDistance: 0
        )
        try repo.insertTrackPoint(point)

        // Delete the ride — should cascade
        try repo.deleteRide(id: ride.id!)

        let points = try repo.fetchTrackPoints(rideId: ride.id!)
        XCTAssertTrue(points.isEmpty)
    }

    func testFetchTrailNames() throws {
        _ = try repo.createRide(trailName: "Alpha Trail")
        _ = try repo.createRide(trailName: "Beta Path")
        _ = try repo.createRide(trailName: "Alpha Trail") // duplicate

        let names = try repo.fetchTrailNames()
        XCTAssertEqual(names.count, 2)
        XCTAssertTrue(names.contains("Alpha Trail"))
        XCTAssertTrue(names.contains("Beta Path"))
    }
}
