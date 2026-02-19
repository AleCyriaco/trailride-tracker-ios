import XCTest
@testable import TrailRideTracker

final class GeoUtilsTests: XCTestCase {

    func testHaversineZeroDistance() {
        let d = GeoUtils.haversineMeters(lat1: 0, lon1: 0, lat2: 0, lon2: 0)
        XCTAssertEqual(d, 0, accuracy: 0.001)
    }

    func testHaversineKnownDistance() {
        // New York (40.7128, -74.0060) to Los Angeles (34.0522, -118.2437)
        // ~3944 km
        let d = GeoUtils.haversineMeters(
            lat1: 40.7128, lon1: -74.0060,
            lat2: 34.0522, lon2: -118.2437
        )
        XCTAssertEqual(d, 3_944_000, accuracy: 50_000) // within 50km
    }

    func testHaversineShortDistance() {
        // ~111 km for 1 degree of latitude at equator
        let d = GeoUtils.haversineMeters(lat1: 0, lon1: 0, lat2: 1, lon2: 0)
        XCTAssertEqual(d, 111_195, accuracy: 500)
    }

    func testHaversineSymmetric() {
        let d1 = GeoUtils.haversineMeters(lat1: 10, lon1: 20, lat2: 30, lon2: 40)
        let d2 = GeoUtils.haversineMeters(lat1: 30, lon1: 40, lat2: 10, lon2: 20)
        XCTAssertEqual(d1, d2, accuracy: 0.001)
    }
}
