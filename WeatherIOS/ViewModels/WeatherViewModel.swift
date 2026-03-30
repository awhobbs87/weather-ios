import Combine
import CoreLocation
import Foundation

@MainActor
final class WeatherViewModel: NSObject, ObservableObject {
    @Published var weather: WeatherPayload?
    @Published var searchText = ""
    @Published var searchResults: [LocationSearchResult] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let weatherService = WeatherService()
    private let locationManager = CLLocationManager()
    private var didRequestInitialWeather = false

    override init() {
        super.init()
        locationManager.delegate = self
    }

    func requestLocationWeatherIfPossible() async {
        guard !didRequestInitialWeather else { return }
        didRequestInitialWeather = true

        switch locationManager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            locationManager.requestLocation()
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        default:
            break
        }
    }

    func runSearch() async {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            searchResults = []
            return
        }

        do {
            searchResults = try await weatherService.searchLocations(query: query)
        } catch {
            errorMessage = "Failed to search locations."
        }
    }

    func select(location: LocationSearchResult) async {
        await loadWeather(latitude: location.latitude, longitude: location.longitude, name: location.displayName)
        searchResults = []
        searchText = location.displayName
    }

    private func loadWeather(latitude: Double, longitude: Double, name: String) async {
        isLoading = true
        errorMessage = nil

        do {
            weather = try await weatherService.fetchWeather(
                latitude: latitude,
                longitude: longitude,
                locationName: name
            )
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}

extension WeatherViewModel: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
        default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }

        Task {
            let locationName = await weatherService.reverseGeocode(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude
            )

            await loadWeather(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude,
                name: locationName
            )
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        errorMessage = "Unable to determine your location."
    }
}
