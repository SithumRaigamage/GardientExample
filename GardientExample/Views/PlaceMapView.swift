//
//  PlaceMapView.swift
//  GardientExample
//
//  Created by Sithum Raigamage on 2025-12-20.
//

import SwiftUI
import MapKit

struct PlaceMapView: View {
    @ObservedObject var viewModel: WeatherDashboardViewModel
    @Environment(\.openURL) private var openURL
    @State private var position: MapCameraPosition = .automatic
    @State private var searchText = ""
    
    var body: some View {
        ZStack {
            GradientBackground(colors: AppGradients.map)
            
            VStack {
                SearchBar(text: $searchText, onFind: {
                    viewModel.searchCity(name: searchText)
                })
                .padding(.bottom, -10)
                
                Text("Place Map")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                    .padding(.top)
                
                // MAP SECTION
                Map(position: $position) {
                    ForEach(viewModel.pois) { poi in
                        Annotation(poi.name, coordinate: CLLocationCoordinate2D(latitude: poi.lat, longitude: poi.lon)) {
                            ZStack {
                                Image(systemName: "mappin.circle.fill")
                                    .font(.title)
                                    .foregroundColor(.red)
                                    .background(Circle().fill(.white))
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                // Zoom to pin (requirement: 500m region)
                                withAnimation {
                                    position = .region(MKCoordinateRegion(
                                        center: CLLocationCoordinate2D(latitude: poi.lat, longitude: poi.lon),
                                        latitudinalMeters: 500,
                                        longitudinalMeters: 500
                                    ))
                                }
                            }
                            .onLongPressGesture(minimumDuration: 0.5) {
                                openGoogleSearch(for: poi.name)
                            }
                        }
                    }
                }
                .frame(height: 350)
                .cornerRadius(15)
                .padding(.horizontal)
                
                // LIST SECTION
                List(viewModel.pois) { poi in
                    Button(action: {
                        // Center map on pin
                        withAnimation {
                            position = .camera(MapCamera(
                                centerCoordinate: CLLocationCoordinate2D(latitude: poi.lat, longitude: poi.lon),
                                distance: 1000
                            ))
                        }
                    }) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(poi.name).fontWeight(.bold)
                                if let addr = poi.address {
                                    Text(addr).font(.caption).opacity(0.8)
                                }
                            }
                            Spacer()
                            Image(systemName: "hand.tap")
                        }
                        .foregroundColor(.white)
                    }
                    .listRowBackground(Color.white.opacity(0.1))
                }
                .scrollContentBackground(.hidden)
            }
        }
        .onAppear {
            updatePositionToCity()
        }
        .onChange(of: viewModel.cityName) {
            updatePositionToCity()
        }
    }
    
    private func updatePositionToCity() {
        if let weather = viewModel.weather {
            position = .region(MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: weather.lat, longitude: weather.lon),
                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            ))
        }
    }
    
    private func openGoogleSearch(for query: String) {
        if let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
           let url = URL(string: "https://www.google.com/search?q=\(encoded)") {
            openURL(url)
        }
    }
}

#Preview {
    PlaceMapView(viewModel: WeatherDashboardViewModel())
}

