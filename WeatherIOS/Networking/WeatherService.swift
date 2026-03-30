import Foundation

struct WeatherService {
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    func fetchWeather(latitude: Double, longitude: Double, locationName: String) async throws -> WeatherPayload {
        let forecastURL = try makeForecastURL(latitude: latitude, longitude: longitude)
        let (data, response) = try await URLSession.shared.data(from: forecastURL)

        guard let httpResponse = response as? HTTPURLResponse, (200 ..< 300).contains(httpResponse.statusCode) else {
            throw WeatherServiceError.requestFailed
        }

        let raw = try decoder.decode(OpenMeteoForecastResponse.self, from: data)

        return WeatherPayload(
            timezone: raw.timezone,
            timezoneAbbreviation: raw.timezoneAbbreviation,
            utcOffsetSeconds: raw.utcOffsetSeconds,
            current: CurrentWeather(
                temperature: raw.current.temperature,
                apparentTemperature: raw.current.apparentTemperature,
                humidity: raw.current.humidity,
                windSpeed: raw.current.windSpeed,
                windDirection: raw.current.windDirection,
                weatherCode: raw.current.weatherCode,
                isDay: raw.current.isDay == 1
            ),
            hourly: raw.hourly.time.indices.map { index in
                HourlyForecast(
                    time: raw.hourly.time[index],
                    temperature: raw.hourly.temperatures[index],
                    weatherCode: raw.hourly.weatherCodes[index],
                    precipitationProbability: raw.hourly.precipitationProbabilities[index]
                )
            },
            daily: raw.daily.time.indices.map { index in
                DailyForecast(
                    date: raw.daily.time[index],
                    temperatureMax: raw.daily.temperatureMax[index],
                    temperatureMin: raw.daily.temperatureMin[index],
                    weatherCode: raw.daily.weatherCodes[index],
                    precipitationProbability: raw.daily.precipitationMax[index],
                    sunrise: raw.daily.sunrise[index],
                    sunset: raw.daily.sunset[index]
                )
            },
            location: LocationInfo(name: locationName, latitude: latitude, longitude: longitude)
        )
    }

    func searchLocations(query: String) async throws -> [LocationSearchResult] {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return []
        }

        var components = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")
        components?.queryItems = [
            URLQueryItem(name: "name", value: query),
            URLQueryItem(name: "count", value: "5"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "format", value: "json")
        ]

        guard let url = components?.url else {
            throw WeatherServiceError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse, (200 ..< 300).contains(httpResponse.statusCode) else {
            throw WeatherServiceError.requestFailed
        }

        let results = try decoder.decode(OpenMeteoSearchResponse.self, from: data)
        return results.results ?? []
    }

    func reverseGeocode(latitude: Double, longitude: Double) async -> String {
        var components = URLComponents(string: "https://nominatim.openstreetmap.org/reverse")
        components?.queryItems = [
            URLQueryItem(name: "format", value: "json"),
            URLQueryItem(name: "lat", value: String(latitude)),
            URLQueryItem(name: "lon", value: String(longitude))
        ]

        guard let url = components?.url else {
            return "Current Location"
        }

        var request = URLRequest(url: url)
        request.setValue("WeatherIOS/1.0", forHTTPHeaderField: "User-Agent")

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let result = try decoder.decode(NominatimResponse.self, from: data)
            return result.address.city ?? result.address.town ?? result.address.village ?? "Current Location"
        } catch {
            return "Current Location"
        }
    }

    private func makeForecastURL(latitude: Double, longitude: Double) throws -> URL {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,wind_direction_10m,weather_code,is_day"),
            URLQueryItem(name: "hourly", value: "temperature_2m,weather_code,precipitation_probability"),
            URLQueryItem(name: "daily", value: "temperature_2m_max,temperature_2m_min,weather_code,precipitation_probability_max,sunrise,sunset"),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "forecast_days", value: "10"),
            URLQueryItem(name: "forecast_hours", value: "48")
        ]

        guard let url = components?.url else {
            throw WeatherServiceError.invalidURL
        }

        return url
    }
}

enum WeatherServiceError: LocalizedError {
    case invalidURL
    case requestFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid request URL."
        case .requestFailed:
            return "Weather request failed."
        }
    }
}

private struct OpenMeteoForecastResponse: Decodable {
    let timezone: String
    let timezoneAbbreviation: String
    let utcOffsetSeconds: Int
    let current: OpenMeteoCurrent
    let hourly: OpenMeteoHourly
    let daily: OpenMeteoDaily

    enum CodingKeys: String, CodingKey {
        case timezone
        case timezoneAbbreviation = "timezone_abbreviation"
        case utcOffsetSeconds = "utc_offset_seconds"
        case current
        case hourly
        case daily
    }
}

private struct OpenMeteoCurrent: Decodable {
    let temperature: Double
    let apparentTemperature: Double
    let humidity: Int
    let windSpeed: Double
    let windDirection: Int
    let weatherCode: Int
    let isDay: Int

    enum CodingKeys: String, CodingKey {
        case temperature = "temperature_2m"
        case apparentTemperature = "apparent_temperature"
        case humidity = "relative_humidity_2m"
        case windSpeed = "wind_speed_10m"
        case windDirection = "wind_direction_10m"
        case weatherCode = "weather_code"
        case isDay = "is_day"
    }
}

private struct OpenMeteoHourly: Decodable {
    let time: [Date]
    let temperatures: [Double]
    let weatherCodes: [Int]
    let precipitationProbabilities: [Int]

    enum CodingKeys: String, CodingKey {
        case time
        case temperatures = "temperature_2m"
        case weatherCodes = "weather_code"
        case precipitationProbabilities = "precipitation_probability"
    }
}

private struct OpenMeteoDaily: Decodable {
    let time: [Date]
    let temperatureMax: [Double]
    let temperatureMin: [Double]
    let weatherCodes: [Int]
    let precipitationMax: [Int]
    let sunrise: [Date]
    let sunset: [Date]

    enum CodingKeys: String, CodingKey {
        case time
        case temperatureMax = "temperature_2m_max"
        case temperatureMin = "temperature_2m_min"
        case weatherCodes = "weather_code"
        case precipitationMax = "precipitation_probability_max"
        case sunrise
        case sunset
    }
}

private struct OpenMeteoSearchResponse: Decodable {
    let results: [LocationSearchResult]?
}

private struct NominatimResponse: Decodable {
    let address: NominatimAddress
}

private struct NominatimAddress: Decodable {
    let city: String?
    let town: String?
    let village: String?
}
