import XCTest
@testable import TrailRideTracker

final class FormattersTests: XCTestCase {

    func testFormatDurationSeconds() {
        XCTAssertEqual(RideFormatters.formatDuration(0), "0:00")
        XCTAssertEqual(RideFormatters.formatDuration(59), "0:59")
    }

    func testFormatDurationMinutes() {
        XCTAssertEqual(RideFormatters.formatDuration(60), "1:00")
        XCTAssertEqual(RideFormatters.formatDuration(125), "2:05")
    }

    func testFormatDurationHours() {
        XCTAssertEqual(RideFormatters.formatDuration(3600), "1:00:00")
        XCTAssertEqual(RideFormatters.formatDuration(3661), "1:01:01")
        XCTAssertEqual(RideFormatters.formatDuration(5025), "1:23:45")
    }

    func testFormatDistanceMeters() {
        XCTAssertEqual(RideFormatters.formatDistance(450), "450 m")
        XCTAssertEqual(RideFormatters.formatDistance(0), "0 m")
    }

    func testFormatDistanceKilometers() {
        XCTAssertEqual(RideFormatters.formatDistance(1000), "1.00 km")
        XCTAssertEqual(RideFormatters.formatDistance(12450.5), "12.45 km")
    }

    func testFormatSpeed() {
        XCTAssertEqual(RideFormatters.formatSpeedKmh(0), "0.0 km/h")
        XCTAssertEqual(RideFormatters.formatSpeedKmh(10), "36.0 km/h")
    }

    func testFormatElevation() {
        XCTAssertEqual(RideFormatters.formatElevation(245.6), "246 m")
        XCTAssertEqual(RideFormatters.formatElevation(0), "0 m")
    }

    func testDateFromMs() {
        let date = RideFormatters.dateFromMs(1_000_000_000_000) // 2001-09-09
        let calendar = Calendar(identifier: .gregorian)
        let components = calendar.dateComponents(in: TimeZone(identifier: "UTC")!, from: date)
        XCTAssertEqual(components.year, 2001)
        XCTAssertEqual(components.month, 9)
        XCTAssertEqual(components.day, 9)
    }
}
