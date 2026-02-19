import Foundation

/// Maps WMO weather codes to SF Symbols.
/// Reference: https://open-meteo.com/en/docs (WMO Weather interpretation codes)
enum WeatherCodeMapper {
    static func sfSymbol(for code: Int) -> String {
        switch code {
        case 0:           return "sun.max.fill"              // Clear sky
        case 1:           return "sun.min.fill"              // Mainly clear
        case 2:           return "cloud.sun.fill"            // Partly cloudy
        case 3:           return "cloud.fill"                // Overcast
        case 45, 48:      return "cloud.fog.fill"            // Fog / Rime fog
        case 51:          return "cloud.drizzle"             // Light drizzle
        case 53:          return "cloud.drizzle.fill"        // Moderate drizzle
        case 55:          return "cloud.drizzle.fill"        // Dense drizzle
        case 56, 57:      return "cloud.sleet"               // Freezing drizzle
        case 61:          return "cloud.rain"                // Slight rain
        case 63:          return "cloud.rain.fill"           // Moderate rain
        case 65:          return "cloud.heavyrain.fill"      // Heavy rain
        case 66, 67:      return "cloud.sleet.fill"          // Freezing rain
        case 71:          return "cloud.snow"                // Slight snow
        case 73:          return "cloud.snow.fill"           // Moderate snow
        case 75:          return "snow"                      // Heavy snow
        case 77:          return "cloud.hail"                // Snow grains
        case 80:          return "cloud.rain"                // Slight rain showers
        case 81:          return "cloud.rain.fill"           // Moderate rain showers
        case 82:          return "cloud.heavyrain.fill"      // Violent rain showers
        case 85:          return "cloud.snow"                // Slight snow showers
        case 86:          return "cloud.snow.fill"           // Heavy snow showers
        case 95:          return "cloud.bolt.fill"           // Thunderstorm
        case 96, 99:      return "cloud.bolt.rain.fill"     // Thunderstorm with hail
        default:          return "questionmark.circle"
        }
    }

    static func description(for code: Int) -> String {
        switch code {
        case 0:           return "Clear sky"
        case 1:           return "Mainly clear"
        case 2:           return "Partly cloudy"
        case 3:           return "Overcast"
        case 45:          return "Fog"
        case 48:          return "Rime fog"
        case 51:          return "Light drizzle"
        case 53:          return "Moderate drizzle"
        case 55:          return "Dense drizzle"
        case 56:          return "Light freezing drizzle"
        case 57:          return "Dense freezing drizzle"
        case 61:          return "Slight rain"
        case 63:          return "Moderate rain"
        case 65:          return "Heavy rain"
        case 66:          return "Light freezing rain"
        case 67:          return "Heavy freezing rain"
        case 71:          return "Slight snow"
        case 73:          return "Moderate snow"
        case 75:          return "Heavy snow"
        case 77:          return "Snow grains"
        case 80:          return "Slight showers"
        case 81:          return "Moderate showers"
        case 82:          return "Violent showers"
        case 85:          return "Slight snow showers"
        case 86:          return "Heavy snow showers"
        case 95:          return "Thunderstorm"
        case 96:          return "Thunderstorm, slight hail"
        case 99:          return "Thunderstorm, heavy hail"
        default:          return "Unknown"
        }
    }
}
