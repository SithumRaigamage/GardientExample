//
//  NowView.swift
//  GardientExample
//
//  Created by Sithum Raigamage on 2025-12-17.
//

import SwiftUI

struct NowView: View {
    @ObservedObject var viewModel: WeatherDashboardViewModel
    @State private var searchText = ""
    
    var body: some View {
        ZStack {
            // Background
            GradientBackground(colors: AppGradients.home)
            
            VStack(spacing: 12) {
                // SearchBar
                SearchBar(text: $searchText, onFind: {
                    viewModel.searchCity(name: searchText)
                })
                .padding(.bottom, -5) // Reduce gap below search bar
                
                if viewModel.isLoading {
                    // Is loading
                    Spacer()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                    Spacer()
                } else if let error = viewModel.errorMessage {
                    // Error view as requested in snippet
                    Spacer()
                    Text("Error")
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.white)
                    Text(error)
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .padding()
                    Spacer()
                } else if let weather = viewModel.weather {
                    // Weather content
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 15) {
                            HStack {
                                // Show City
                                Text(viewModel.cityName)
                                    .font(.system(size: 32, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                    .shadow(radius: 2)
                                
                                Spacer()
                                
                                // Show Date
                                Text(viewModel.formatDate(weather.current.dt))
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            .padding(.horizontal, 25)
                            .padding(.top, 5)
                            
                            // Combined Weather Card
                            VStack(spacing: 0) {
                                // Top Section: Temp, Description, and Icon
                                VStack(alignment: .leading, spacing: 0) {
                                    HStack(alignment: .center) {
                                        Text("\(Int(weather.current.temp))°C")
                                            .font(.system(size: 70, weight: .thin))
                                            .foregroundColor(.white)
                                        
                                        Spacer()
                                        
                                        Image(systemName: weather.current.weather.first?.systemIcon ?? "sun.max.fill")
                                            .resizable()
                                            .renderingMode(.original)
                                            .aspectRatio(contentMode: .fit)
                                            .frame(width: 80, height: 80)
                                            .shadow(radius: 5)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text(weather.current.weather.first?.description.capitalized ?? "")
                                            .font(.title3.bold())
                                            .foregroundColor(.white)
                                        
                                        if let daily = weather.daily?.first {
                                            HStack(spacing: 15) {
                                                Label("\(Int(daily.temp.min))°", systemImage: "arrow.down")
                                                Label("\(Int(daily.temp.max))°", systemImage: "arrow.up")
                                            }
                                            .font(.subheadline)
                                            .foregroundColor(.white.opacity(0.9))
                                            .padding(.top, 2)
                                        }
                                    }
                                    .padding(.top, -5)
                                }
                                .padding(.horizontal, 30)
                                .padding(.top, 25)
                                .padding(.bottom, 15)
                                
                                // Separator Line
                                Rectangle()
                                    .fill(Color.white.opacity(0.2))
                                    .frame(height: 1)
                                    .padding(.horizontal, 30)
                                
                                // Bottom Section: Metrics
                                VStack(spacing: 15) {
                                    HStack(alignment: .center) {
                                        HStack(spacing: 12) {
                                            Image(systemName: "humidity")
                                                .font(.headline)
                                            Text("Humidity")
                                                .font(.caption).opacity(0.7)
                                        }
                                        Spacer()
                                        
                                        Text("\(weather.current.humidity)%")
                                            .font(.headline)
                                    }
                                                                    
                                    HStack(alignment: .center) {
                                        HStack(spacing: 12) {
                                            Image(systemName: "wind")
                                                .font(.headline)
                                            Text("Wind").font(.caption).opacity(0.7)
                                        }
                                        Spacer()
                                        Text("\(Int(weather.current.windSpeed))m/s")
                                            .font(.headline)
                                    }
                                                                    
                                    HStack(alignment: .center) {
                                        HStack(spacing: 12) {
                                            Image(systemName: "thermometer.medium")
                                                .font(.headline)
                                            Text("Feels Like").font(.caption).opacity(0.7)
                                        }
                                        Spacer()
                                        Text("\(Int(weather.current.feelsLike))°")
                                            .font(.headline)
                                    }

                                    HStack(alignment: .center) {
                                        HStack(spacing: 12) {
                                            Image(systemName: "sunrise")
                                                .font(.headline)
                                            Text("Sunrise").font(.caption).opacity(0.7)
                                        }
                                        Spacer()
                                        Text(viewModel.formatTime(weather.current.sunrise))
                                            .font(.headline)
                                    }

                                    HStack(alignment: .center) {
                                        HStack(spacing: 12) {
                                            Image(systemName: "sunset")
                                                .font(.headline)
                                            Text("Sunset").font(.caption).opacity(0.7)
                                        }
                                        Spacer()
                                        Text(viewModel.formatTime(weather.current.sunset))
                                            .font(.headline)
                                    }

                                    HStack(alignment: .center) {
                                        HStack(spacing: 12) {
                                            Image(systemName: "gauge.with.dots.needle.0percent")
                                                .font(.headline)
                                            Text("Pressure").font(.caption).opacity(0.7)
                                        }
                                        Spacer()
                                        Text("\(weather.current.pressure) hPa")
                                            .font(.headline)
                                    }
                                }
                                .padding(.vertical, 20)
                                .padding(.horizontal, 40)
                                .foregroundColor(.white)
                                
                                Rectangle()
                                    .fill(Color.white.opacity(0.2))
                                    .frame(height: 1)
                                    .padding(.horizontal, 30)
                                
                                // Advisory
                                let adviceCategory = WeatherAdviceCategory.from(
                                    temp: weather.current.temp,
                                    description: weather.current.weather.first?.description ?? ""
                                )
                                
                                HStack(spacing: 15) {
                                    Image(systemName: adviceCategory.icon)
                                        .font(.system(size: 24))
                                        .foregroundColor(adviceCategory.color)
                                        .frame(width: 40)
                                    
                                    Text(adviceCategory.adviceText)
                                        .font(.subheadline.bold())
                                        .foregroundColor(.white)
                                        .multilineTextAlignment(.leading)
                                    
                                    Spacer()
                                }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(12)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 30)
                                    .fill(Color.white.opacity(0.15))
                                    .background(
                                        RoundedRectangle(cornerRadius: 30)
                                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                        )
                            )
                            .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 8)
                            .padding(.horizontal)
                        }
                    }
                }
                Spacer()
            }
        }
    }
}

#Preview {
    NowView(viewModel: WeatherDashboardViewModel())
}
