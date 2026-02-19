import XCTest
@testable import TrailRideTracker

final class WeatherParsingTests: XCTestCase {

    func testWeatherCodeMapperClearSky() {
        XCTAssertEqual(WeatherCodeMapper.sfSymbol(for: 0), "sun.max.fill")
        XCTAssertEqual(WeatherCodeMapper.description(for: 0), "Clear sky")
    }

    func testWeatherCodeMapperPartlyCloudy() {
        XCTAssertEqual(WeatherCodeMapper.sfSymbol(for: 2), "cloud.sun.fill")
        XCTAssertEqual(WeatherCodeMapper.description(for: 2), "Partly cloudy")
    }

    func testWeatherCodeMapperRain() {
        XCTAssertEqual(WeatherCodeMapper.sfSymbol(for: 63), "cloud.rain.fill")
        XCTAssertEqual(WeatherCodeMapper.description(for: 63), "Moderate rain")
    }

    func testWeatherCodeMapperThunderstorm() {
        XCTAssertEqual(WeatherCodeMapper.sfSymbol(for: 95), "cloud.bolt.fill")
        XCTAssertEqual(WeatherCodeMapper.description(for: 95), "Thunderstorm")
    }

    func testWeatherCodeMapperSnow() {
        XCTAssertEqual(WeatherCodeMapper.sfSymbol(for: 75), "snow")
        XCTAssertEqual(WeatherCodeMapper.description(for: 75), "Heavy snow")
    }

    func testWeatherCodeMapperFog() {
        XCTAssertEqual(WeatherCodeMapper.sfSymbol(for: 45), "cloud.fog.fill")
        XCTAssertEqual(WeatherCodeMapper.description(for: 45), "Fog")
    }

    func testWeatherCodeMapperUnknown() {
        XCTAssertEqual(WeatherCodeMapper.sfSymbol(for: 999), "questionmark.circle")
        XCTAssertEqual(WeatherCodeMapper.description(for: 999), "Unknown")
    }

    func testWeatherReadingOfflineFallback() {
        let reading = WeatherReading(temperatureC: 0, windspeedKmh: 0, weatherCode: 0, source: "offline-fallback")
        XCTAssertEqual(reading.source, "offline-fallback")
        XCTAssertEqual(reading.temperatureC, 0)
    }
}
