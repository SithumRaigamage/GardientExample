import SwiftUI

struct RootView: View {
    @StateObject private var viewModel = WeatherDashboardViewModel()
    
    @State private var showSettings = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            TabView(selection: $viewModel.selectedTab) {
            // Tab 1: Now
            NowView(viewModel: viewModel)
                .tag(0)
                .tabItem {
                    Label("Now", systemImage: "clock.fill")
                }
            
            // Tab 2: 8-Day Weather
            ForecastView(viewModel: viewModel)
                .tag(1)
                .tabItem {
                    Label("Forecast", systemImage: "calendar")
                }
            
            // Tab 3: Place Map
            PlaceMapView(viewModel: viewModel)
                .tag(2)
                .tabItem {
                    Label("Map", systemImage: "map.fill")
                }
            
            // Tab 4: Stored Places
            StoredPlacesView(viewModel: viewModel)
                .tag(3)
                .tabItem {
                    Label("Stored", systemImage: "list.bullet.rectangle.fill")
                }
            
            AssistantView()
                .tabItem {
                    Label("Assistant", systemImage: "message.fill")
                }
                .tag(4)
        }
            .onAppear {
                Task {
                    await viewModel.setup() // Load London on launch
                }
            }
            .tint(.white) // Make the tab selection white for better visibility on gradients
            .alert("Notice", isPresented: $viewModel.showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.alertMessage ?? "")
            }

            // Settings Button
            Button(action: { showSettings = true }) {
                Image(systemName: "gearshape.fill")
                    .font(.title2)
                    .padding(16)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
                    .shadow(radius: 4)
            }
            .padding([.top, .trailing], 24)
            .accessibilityLabel("Settings")
        }
    }
}

#Preview {
    RootView()
}
