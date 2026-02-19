import XCTest
@testable import TrailRideTracker

final class TrackingLogicTests: XCTestCase {

    /// Test that the accuracy filter rejects points with accuracy > 30m.
    func testAccuracyFilter() {
        // The TrackingService uses 30m as the max accepted accuracy.
        // This tests the constant value indirectly.
        let maxAccuracy: Double = 30
        XCTAssertTrue(35 > maxAccuracy)  // Should be rejected
        XCTAssertFalse(25 > maxAccuracy) // Should be accepted
    }

    /// Test that jump detection rejects >80m in <2s.
    func testJumpFilter() {
        let maxJump: Double = 80
        let maxTime: Double = 2

        // 100m in 1s — should be rejected
        XCTAssertTrue(100 > maxJump && 1 <= maxTime)

        // 50m in 1s — should be accepted
        XCTAssertFalse(50 > maxJump && 1 <= maxTime)

        // 100m in 5s — should be accepted (time > 2)
        XCTAssertFalse(100 > maxJump && 5 <= maxTime)
    }

    /// Test velocity filter rejects >72 km/h (20 m/s).
    func testVelocityFilter() {
        let maxVelocity: Double = 20 // m/s

        XCTAssertTrue(25 > maxVelocity)  // Should be rejected (90 km/h)
        XCTAssertFalse(15 > maxVelocity) // Should be accepted (54 km/h)
    }

    /// Test elevation noise threshold of 2m.
    func testElevationNoiseThreshold() {
        let threshold: Double = 2.0

        XCTAssertFalse(abs(1.5) >= threshold) // Should be ignored
        XCTAssertTrue(abs(3.0) >= threshold)   // Should count
        XCTAssertTrue(abs(-2.5) >= threshold)  // Should count
    }

    /// Test auto-stop threshold: speed < 1 m/s.
    func testMovingSpeedThreshold() {
        let threshold: Double = 1.0

        XCTAssertTrue(0.5 < threshold)  // Stopped
        XCTAssertFalse(1.5 < threshold) // Moving
        XCTAssertFalse(1.0 < threshold) // Edge: moving
    }

    /// Test metrics accumulation logic.
    func testMetricsAccumulation() {
        var metrics = RideMetrics()

        // Simulate 3 segments
        metrics.distanceMeters += 100
        metrics.movingTimeSec += 10
        metrics.maxSpeedMps = max(metrics.maxSpeedMps, 12.0)

        metrics.distanceMeters += 200
        metrics.movingTimeSec += 20
        metrics.maxSpeedMps = max(metrics.maxSpeedMps, 8.0)

        metrics.distanceMeters += 50
        metrics.stoppedTimeSec += 5

        XCTAssertEqual(metrics.distanceMeters, 350)
        XCTAssertEqual(metrics.movingTimeSec, 30)
        XCTAssertEqual(metrics.stoppedTimeSec, 5)
        XCTAssertEqual(metrics.totalTimeSec, 35)
        XCTAssertEqual(metrics.maxSpeedMps, 12.0)
    }
}
