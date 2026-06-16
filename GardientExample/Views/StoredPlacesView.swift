import SwiftUI

struct StoredPlacesView: View {
    @ObservedObject var viewModel: WeatherDashboardViewModel
    @Environment(\.openURL) private var openURL
    @State private var searchText = ""
    
    var body: some View {
        ZStack {
            GradientBackground(colors: AppGradients.profile)
            
            VStack {
                SearchBar(text: $searchText, onFind: {
                    viewModel.searchCity(name: searchText)
                })
                .padding(.bottom, -10)
                
                Text("Stored Places")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                    .padding(.top)
                
                List {
                    ForEach(viewModel.savedLocations) { location in
                        VStack(alignment: .leading) {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(location.cityName)
                                        .font(.headline)
                                    Text("\(location.lat, specifier: "%.2f"), \(location.lon, specifier: "%.2f")")
                                        .font(.caption)
                                        .opacity(0.7)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.searchCity(name: location.cityName)
                            viewModel.selectedTab = 0 // Switch to "Now" tab
                        }
                        .onLongPressGesture {
                            openGoogleSearch(for: location.cityName)
                        }
                        .foregroundColor(.white)
                        .listRowBackground(Color.white.opacity(0.1))
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                if let index = viewModel.savedLocations.firstIndex(where: { $0.id == location.id }) {
                                    viewModel.deleteLocation(at: IndexSet(integer: index))
                                }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                    .onDelete { offsets in
                        viewModel.deleteLocation(at: offsets)
                    }
                }
                .scrollContentBackground(.hidden)
            }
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
    StoredPlacesView(viewModel: WeatherDashboardViewModel())
}

