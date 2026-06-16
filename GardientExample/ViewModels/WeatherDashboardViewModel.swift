import Foundation
import SwiftUI
import Combine
import CoreLocation
import MapKit

@MainActor
class WeatherDashboardViewModel: ObservableObject {
    @Published var weather: WeatherResponse?
    @Published var pois: [POI] = []
    @Published var cityName: String {
        didSet {
            UserDefaults.standard.set(cityName, forKey: "lastSearchedCity")
        }
    }
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var alertMessage: String?
    @Published var showAlert = false
    @Published var selectedTab: Int = 0
    
    // The "AppStorage" equivalent in the ViewModel for the list of places
    @Published var savedLocations: [SavedLocation] = [] {
        didSet {
            saveLocationsToPersistentStorage()
        }
    }
    
    // Default London Coords
    private let londonLat = 51.5074
    private let londonLon = -0.1278
    private let locationsKey = "saved_locations_json"
    
    init() {
        // Load the persisted current city name
        self.cityName = UserDefaults.standard.string(forKey: "lastSearchedCity") ?? "London"
        
        // Load the list of saved locations from JSON in UserDefaults
        loadLocationsFromPersistentStorage()
    }
    
    func setup() async {
        // Automatically search for the persisted city on launch
        searchCity(name: cityName)
    }
    
    func loadDefaultWeather() {
        Task {
            await loadLocation(lat: londonLat, lon: londonLon, name: "London", isManualSearch: false)
        }
    }
    
    // Core function to search/fetch data
    func searchCity(name: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        
        Task {
            // Check list first with user input
            if let saved = fetchSavedLocation(name: trimmedName) {
                await loadFromSaved(saved)
            } else {
                // Try CLGeocoder first
                do {
                    let geocoder = CLGeocoder()
                    let placemarks = try await geocoder.geocodeAddressString(trimmedName)
                    
                    guard let location = placemarks.first?.location,
                          let foundName = placemarks.first?.locality ?? placemarks.first?.name else {
                        // Fallback to API-based geocoding
                        try await searchCityViaAPI(trimmedName)
                        return
                    }
                    
                    let canonicalName = foundName.trimmingCharacters(in: .whitespacesAndNewlines)
                    if let canonicalSaved = fetchSavedLocation(name: canonicalName) {
                        await loadFromSaved(canonicalSaved)
                    } else {
                        await loadLocation(lat: location.coordinate.latitude, 
                                         lon: location.coordinate.longitude, 
                                         name: canonicalName, 
                                         isManualSearch: true)
                    }
                } catch {
                    // Fallback to API-based geocoding
                    do {
                        try await searchCityViaAPI(trimmedName)
                    } catch {
                        handleError("Could not find city: \(trimmedName). Reverting to London.")
                    }
                }
            }
        }
    }
    
    private func searchCityViaAPI(_ cityName: String) async throws {
        let (lat, lon, foundName) = try await WeatherService.shared.fetchCoordinates(cityName: cityName)
        
        // Check if we have this city saved
        if let canonicalSaved = fetchSavedLocation(name: foundName) {
            await loadFromSaved(canonicalSaved)
        } else {
            await loadLocation(lat: lat, lon: lon, name: foundName, isManualSearch: true)
        }
    }
    
    // Load a specific location (either manually searched or default)
    func loadLocation(lat: Double, lon: Double, name: String, isManualSearch: Bool) async {
        isLoading = true
        self.cityName = name
        
        // 1. Fetch POIs first
        self.pois = await fetchPOIsFromMapKit(lat: lat, lon: lon)
        
        // 2. Save location immediately if it's a manual search
        if isManualSearch {
            saveLocationToList(name: name, lat: lat, lon: lon, pois: self.pois)
            showNotification(message: "\(name) saved to your locations!")
        }
        
        // 3. Attempt weather fetch
        do {
            self.weather = try await WeatherService.shared.fetchWeather(lat: lat, lon: lon)
        } catch {
            print("Weather fetch failed: \(error)")
            self.errorMessage = "Weather data unavailable. Please check your connection."
        }
        
        isLoading = false
    }
    
    private func fetchPOIsFromMapKit(lat: Double, lon: Double) async -> [POI] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = "tourist attractions"
        request.region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: lat, longitude: lon),
            latitudinalMeters: 2000,
            longitudinalMeters: 2000
        )
        
        let search = MKLocalSearch(request: request)
        do {
            let response = try await search.start()
            return response.mapItems.prefix(5).map { item in
                POI(name: item.name ?? "Unknown Place",
                    lat: item.placemark.coordinate.latitude,
                    lon: item.placemark.coordinate.longitude,
                    address: item.placemark.title)
            }
        } catch {
            print("POI search failed: \(error)")
            return []
        }
    }
    
    private func loadFromSaved(_ location: SavedLocation) async {
        self.cityName = location.cityName
        self.pois = location.pois.map { POI(name: $0.name, lat: $0.lat, lon: $0.lon, address: $0.address) }
        
        do {
            self.weather = try await WeatherService.shared.fetchWeather(lat: location.lat, lon: location.lon)
            showNotification(message: "\(location.cityName) loaded from local storage.")
        } catch {
            handleError("Weather update failed for \(location.cityName).")
        }
        
        isLoading = false
    }
    
    // PERSISTENCE HELPERS
    private func fetchSavedLocation(name: String) -> SavedLocation? {
        let trimmedLower = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return savedLocations.first { $0.cityName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == trimmedLower }
    }
    
    private func saveLocationToList(name: String, lat: Double, lon: Double, pois: [POI]) {
        // Remove existing entry for this city to prevent duplicates
        savedLocations.removeAll { $0.cityName.lowercased() == name.lowercased() }
        
        let newPois = pois.map { SavedPOI(name: $0.name, lat: $0.lat, lon: $0.lon, address: $0.address) }
        let newLocation = SavedLocation(cityName: name, lat: lat, lon: lon, pois: newPois)
        
        savedLocations.insert(newLocation, at: 0)
    }
    
    func deleteLocation(at offsets: IndexSet) {
        savedLocations.remove(atOffsets: offsets)
    }
    
    private func saveLocationsToPersistentStorage() {
        if let encoded = try? JSONEncoder().encode(savedLocations) {
            UserDefaults.standard.set(encoded, forKey: locationsKey)
            print("Successfully saved \(savedLocations.count) locations to UserDefaults.")
        }
    }
    
    private func loadLocationsFromPersistentStorage() {
        if let data = UserDefaults.standard.data(forKey: locationsKey),
           let decoded = try? JSONDecoder().decode([SavedLocation].self, from: data) {
            self.savedLocations = decoded
            print("Loaded \(decoded.count) locations from UserDefaults.")
        }
    }
    
    private func handleError(_ message: String) {
        alertMessage = message
        showAlert = true
        Task {
            await loadLocation(lat: londonLat, lon: londonLon, name: "London", isManualSearch: false)
        }
    }
    
    private func showNotification(message: String) {
        alertMessage = message
        showAlert = true
    }
    
    // Helper to format date
    func formatDate(_ timestamp: Int) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp))
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
    
    func formatTime(_ timestamp: Int?) -> String {
        guard let timestamp = timestamp else { return "--:--" }
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp))
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
