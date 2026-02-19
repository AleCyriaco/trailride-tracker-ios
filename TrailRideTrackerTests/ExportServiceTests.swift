import XCTest
@testable import TrailRideTracker

final class ExportServiceTests: XCTestCase {
    private let service = ExportService()

    private func makeSampleDetail() -> RideDetail {
        let ride = Ride(
            id: 1,
            trailName: "Test Trail & <Park>",
            startTs: 1700000000000,
            endTs: 1700003600000,
            status: .completed,
            distanceMeters: 5000,
            totalTimeSec: 3600,
            movingTimeSec: 3000,
            stoppedTimeSec: 600,
            avgSpeedMps: 1.67,
            maxSpeedMps: 5.0,
            elevationGainMeters: 150,
            elevationLossMeters: 120,
            notes: nil
        )

        let points = [
            TrackPoint(id: 1, rideId: 1, ts: 1700000000000, lat: 40.0, lon: -74.0, altitude: 100, accuracy: 5, speed: 2, segmentDistance: 0),
            TrackPoint(id: 2, rideId: 1, ts: 1700000010000, lat: 40.001, lon: -74.001, altitude: 105, accuracy: 5, speed: 2, segmentDistance: 150),
            TrackPoint(id: 3, rideId: 1, ts: 1700000020000, lat: 40.002, lon: -74.002, altitude: 110, accuracy: 5, speed: 2, segmentDistance: 150),
        ]

        return RideDetail(
            ride: ride,
            trackPoints: points,
            stops: [],
            weatherSnapshots: [],
            sensorSamples: [],
            healthSummary: nil,
            healthSamples: []
        )
    }

    func testGenerateGPX() throws {
        let detail = makeSampleDetail()
        let url = service.generateGPX(detail: detail)
        XCTAssertNotNil(url)

        let content = try String(contentsOf: url!, encoding: .utf8)
        XCTAssertTrue(content.contains("<?xml"))
        XCTAssertTrue(content.contains("<gpx"))
        XCTAssertTrue(content.contains("Test Trail &amp; &lt;Park&gt;"))
        XCTAssertTrue(content.contains("<trkpt"))
        XCTAssertTrue(content.contains("lat=\"40.0\""))
        XCTAssertTrue(content.contains("<ele>100.0</ele>"))
    }

    func testGenerateGeoJSON() throws {
        let detail = makeSampleDetail()
        let url = service.generateGeoJSON(detail: detail)
        XCTAssertNotNil(url)

        let content = try String(contentsOf: url!, encoding: .utf8)
        XCTAssertTrue(content.contains("FeatureCollection"))
        XCTAssertTrue(content.contains("LineString"))
        XCTAssertTrue(content.contains("Test Trail & <Park>"))
        // GeoJSON uses [lon, lat] order
        XCTAssertTrue(content.contains("-74"))
    }
}
