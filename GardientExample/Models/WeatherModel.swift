//
//  WeatherModel.swift
//  GardientExample
//
//  Created by Sithum Raigamage on 2025-12-20.
//

import Foundation
import SwiftUI

// MARK: - WeatherCondition
enum WeatherCondition: String, Codable, CaseIterable {
    case thunderstorm, drizzle, rain, snow, fog, clear, clouds, unknown
}


// MARK: - Point of Interest
struct POI: Identifiable, Codable {
    var id = UUID()
    let name: String
    let lat: Double
    let lon: Double
    let address: String?
}


// MARK: - GeocodingLocation
struct GeocodingLocation: Codable {
    let name: String
    let lat: Double
    let lon: Double
    let country: String
    let state: String?
}

// MARK: - WeatherResponse
struct WeatherResponse: Codable {
    let lat: Double
    let lon: Double
    let timezone: String
    let timezoneOffset: Int
    let current: Current
    let daily: [Daily]?
    let aqi: Double? // Air Quality Index (optional)
    let pollen: Double? // Pollen count (optional)
    
    enum CodingKeys: String, CodingKey {
        case lat, lon, timezone
        case timezoneOffset = "timezone_offset"
        case current, daily, aqi, pollen
    }
}

// MARK: - Current
struct Current: Codable {
    let dt: Int
    let sunrise: Int?
    let sunset: Int?
    let temp: Double
    let feelsLike: Double
    let pressure: Int
    let humidity: Int
    let dewPoint: Double
    let uvi: Double
    let clouds: Int
    let visibility: Int
    let windSpeed: Double
    let windDeg: Int
    let weather: [Weather]
    
    enum CodingKeys: String, CodingKey {
        case dt, sunrise, sunset, temp
        case feelsLike = "feels_like"
        case pressure, humidity
        case dewPoint = "dew_point"
        case uvi, clouds, visibility
        case windSpeed = "wind_speed"
        case windDeg = "wind_deg"
        case weather
    }
}

// MARK: - Weather
struct Weather: Codable {
    let id: Int
    let main: String
    let description: String
    let icon: String
    
    var systemIcon: String {
        switch id {
        case 200...232: return "cloud.bolt.rain.fill"
        case 300...321: return "cloud.drizzle.fill"
        case 500...531: return "cloud.rain.fill"
        case 600...622: return "cloud.snow.fill"
        case 701...781: return "cloud.fog.fill"
        case 800: return "sun.max.fill"
        case 801...804: return "cloud.fill"
        default: return "questionmark"
        }
    }

    var condition: WeatherCondition {
        switch id {
        case 200...232: return .thunderstorm
        case 300...321: return .drizzle
        case 500...531: return .rain
        case 600...622: return .snow
        case 701...781: return .fog
        case 800: return .clear
        case 801...804: return .clouds
        default: return .unknown
        }
    }
}

// MARK: - Daily
struct Daily: Codable {
    let dt: Int
    let sunrise: Int?
    let sunset: Int?
    let summary: String?
    let temp: Temp
    let weather: [Weather]
    
    enum CodingKeys: String, CodingKey {
        case dt, sunrise, sunset, summary, temp, weather
    }
}

// MARK: - Temp
struct Temp: Codable {
    let day: Double
    let min: Double
    let max: Double
    let night: Double
    let eve: Double
    let morn: Double
}
