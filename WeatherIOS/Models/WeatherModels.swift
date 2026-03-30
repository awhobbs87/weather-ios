import Foundation

struct WeatherPayload: Decodable {
    let timezone: String
    let timezoneAbbreviation: String
    let utcOffsetSeconds: Int
    let current: CurrentWeather
    let hourly: [HourlyForecast]
    let daily: [DailyForecast]
    let location: LocationInfo
}

struct LocationInfo: Decodable {
    let name: String
    let latitude: Double
    let longitude: Double
}

struct CurrentWeather: Decodable {
    let temperature: Double
    let apparentTemperature: Double
    let humidity: Int
    let windSpeed: Double
    let windDirection: Int
    let weatherCode: Int
    let isDay: Bool
}

struct HourlyForecast: Decodable, Identifiable {
    let time: Date
    let temperature: Double
    let weatherCode: Int
    let precipitationProbability: Int

    var id: Date { time }
}

struct DailyForecast: Decodable, Identifiable {
    let date: Date
    let temperatureMax: Double
    let temperatureMin: Double
    let weatherCode: Int
    let precipitationProbability: Int
    let sunrise: Date
    let sunset: Date

    var id: Date { date }
}

struct LocationSearchResult: Decodable, Identifiable {
    let id: Int
    let name: String
    let latitude: Double
    let longitude: Double
    let country: String
    let admin1: String?

    var subtitle: String {
        [admin1, country]
            .compactMap { $0 }
            .joined(separator: ", ")
    }

    var displayName: String {
        let parts = [name, admin1, country].compactMap { $0 }
        return parts.joined(separator: ", ")
    }
}

enum WeatherIcon {
    static func symbolName(for code: Int, isDay: Bool = true) -> String {
        switch code {
        case 0:
            return isDay ? "sun.max.fill" : "moon.stars.fill"
        case 1, 2:
            return isDay ? "cloud.sun.fill" : "cloud.moon.fill"
        case 3:
            return "cloud.fill"
        case 45, 48:
            return "cloud.fog.fill"
        case 51, 53, 55, 61, 63, 65, 80, 81, 82:
            return "cloud.rain.fill"
        case 56, 57, 66, 67, 71, 73, 75, 77, 85, 86:
            return "cloud.snow.fill"
        case 95, 96, 99:
            return "cloud.bolt.rain.fill"
        default:
            return "cloud.fill"
        }
    }

    static func description(for code: Int) -> String {
        switch code {
        case 0: return "Clear sky"
        case 1: return "Mainly clear"
        case 2: return "Partly cloudy"
        case 3: return "Overcast"
        case 45, 48: return "Foggy"
        case 51, 53, 55: return "Drizzle"
        case 56, 57: return "Freezing drizzle"
        case 61, 63, 65: return "Rain"
        case 66, 67: return "Freezing rain"
        case 71, 73, 75, 77, 85, 86: return "Snow"
        case 80, 81, 82: return "Rain showers"
        case 95, 96, 99: return "Thunderstorm"
        default: return "Unknown"
        }
    }
}
