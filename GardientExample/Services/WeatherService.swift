//
//  WeatherService.swift
//  GardientExample
//
//  Created by Sithum Raigamage on 2025-12-20.
//

import Foundation

class WeatherService {
    static let shared = WeatherService()
    
    // REPLACE WITH YOUR REAL API KEY
    private let apiKey = ""
    
    private init() {}
    
    enum WeatherError: Error {
        case invalidURL
        case decodingError
        case serverError(String)
        case noResults
    }
    
    func fetchWeather(lat: Double, lon: Double) async throws -> WeatherResponse {
        let urlString = "https://api.openweathermap.org/data/3.0/onecall?lat=\(lat)&lon=\(lon)&exclude=minutely,hourly,alerts&appid=\(apiKey)&units=metric"
        
        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw WeatherError.serverError("Bad response code for Weather")
        }
        
        return try JSONDecoder().decode(WeatherResponse.self, from: data)
    }
    
    func fetchCoordinates(cityName: String) async throws -> (lat: Double, lon: Double, cityName: String) {
        let encodedCity = cityName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? cityName
        let urlString = "https://api.openweathermap.org/geo/1.0/direct?q=\(encodedCity)&limit=1&appid=\(apiKey)"
        
        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw WeatherError.serverError("Bad response code for Geocoding")
        }
        
        let locations = try JSONDecoder().decode([GeocodingLocation].self, from: data)
        
        guard let first = locations.first else {
            throw WeatherError.noResults
        }
        
        return (lat: first.lat, lon: first.lon, cityName: first.name)
    }
}
