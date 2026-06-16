//
//  ForecastView.swift
//  GardientExample
//
//  Created by Sithum Raigamage on 2025-12-20.
//

import SwiftUI
import Charts

struct ForecastView: View {
    @ObservedObject var viewModel: WeatherDashboardViewModel
    @State private var searchText = ""
    
    var body: some View {
        ZStack {
            GradientBackground(colors: AppGradients.forecast)
            
            VStack {
                SearchBar(text: $searchText, onFind: {
                    viewModel.searchCity(name: searchText)
                })
                .padding(.bottom, -10)
                
                Text("8-Day Weather")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                    .padding(.top)
                
                if let weather = viewModel.weather, let daily = weather.daily {
                    // Bar Chart Section
                    VStack(alignment: .leading) {
                        Text("Temperature Trends")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.horizontal)
                        
                        Chart {
                            ForEach(daily, id: \.dt) { day in
                                BarMark(
                                    x: .value("Day", formatDay(day.dt)),
                                    y: .value("Temperature", day.temp.min)
                                )
                                .foregroundStyle(.blue)
                                .position(by: .value("Type", "Min"))
                                .cornerRadius(5)
                                
                                BarMark(
                                    x: .value("Day", formatDay(day.dt)),
                                    y: .value("Temperature", day.temp.max)
                                )
                                .foregroundStyle(.orange)
                                .position(by: .value("Type", "Max"))
                                .cornerRadius(5)
                            }
                        }
                        .frame(height: 200)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(15)
                        .padding(.horizontal)
                    }
                    
                    // List Section
                    List {
                        ForEach(daily, id: \.dt) { day in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(formatDay(day.dt, full: true))
                                        .frame(width: 100, alignment: .leading)
                                    
                                    Spacer()
                                    
                                    Image(systemName: day.weather.first?.systemIcon ?? "sun.max.fill")
                                        .renderingMode(.original)
                                    
                                    Spacer()
                                    
                                    Text("\(Int(day.temp.max))°")
                                        .fontWeight(.bold)
                                    Text("\(Int(day.temp.min))°")
                                        .foregroundColor(.secondary)
                                }
                                
                                if let summary = day.summary {
                                    Text(summary)
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.7))
                                        .lineLimit(2)
                                }
                            }
                            .listRowBackground(Color.white.opacity(0.1))
                            .foregroundColor(.white)
                            .padding(.vertical, 4)
                        }
                    }
                    .scrollContentBackground(.hidden)
                } else {
                    Spacer()
                    ProgressView().tint(.white)
                    Spacer()
                }
            }
        }
    }
    
    func formatDay(_ timestamp: Int, full: Bool = false) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp))
        let formatter = DateFormatter()
        formatter.dateFormat = full ? "EEEE, MMM d" : "EEE"
        return formatter.string(from: date)
    }
}

#Preview {
    ForecastView(viewModel: WeatherDashboardViewModel())
}
