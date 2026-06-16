//
//  LocationModel.swift
//  GardientExample
//
//  Created by Sithum Raigamage on 2025-12-20.
//

import Foundation

// Converted from @Model classes to Codable structs for AppStorage usage
struct SavedLocation: Codable, Identifiable {
    var id: String
    var cityName: String
    var lat: Double
    var lon: Double
    var dateAdded: Date
    var pois: [SavedPOI]
    
    init(id: String = UUID().uuidString, cityName: String, lat: Double, lon: Double, dateAdded: Date = Date(), pois: [SavedPOI] = []) {
        self.id = id
        self.cityName = cityName
        self.lat = lat
        self.lon = lon
        self.dateAdded = dateAdded
        self.pois = pois
    }
}

struct SavedPOI: Codable, Identifiable {
    var id: String
    var name: String
    var lat: Double
    var lon: Double
    var address: String?
    
    init(id: String = UUID().uuidString, name: String, lat: Double, lon: Double, address: String? = nil) {
        self.id = id
        self.name = name
        self.lat = lat
        self.lon = lon
        self.address = address
    }
}
