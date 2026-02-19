import Foundation

struct WeatherReading {
    let temperatureC: Double
    let windspeedKmh: Double
    let weatherCode: Int
    let source: String
}

final class WeatherService {
    private let session = URLSession.shared

    func fetchCurrent(lat: Double, lon: Double) async -> WeatherReading {
        let urlString = "https://api.open-meteo.com/v1/forecast"
            + "?latitude=\(lat)&longitude=\(lon)"
            + "&current=temperature_2m,weather_code,wind_speed_10m"
            + "&timezone=auto"

        guard let url = URL(string: urlString) else {
            return offlineFallback()
        }

        do {
            let (data, _) = try await session.data(from: url)
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let current = json["current"] as? [String: Any] else {
                return offlineFallback()
            }

            return WeatherReading(
                temperatureC: current["temperature_2m"] as? Double ?? 0,
                windspeedKmh: current["wind_speed_10m"] as? Double ?? 0,
                weatherCode: current["weather_code"] as? Int ?? 0,
                source: "open-meteo"
            )
        } catch {
            return offlineFallback()
        }
    }

    private func offlineFallback() -> WeatherReading {
        WeatherReading(temperatureC: 0, windspeedKmh: 0, weatherCode: 0, source: "offline-fallback")
    }
}
