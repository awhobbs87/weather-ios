import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = WeatherViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.10, green: 0.18, blue: 0.36),
                        Color(red: 0.20, green: 0.35, blue: 0.62),
                        Color(red: 0.86, green: 0.92, blue: 0.98)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        searchSection

                        if let errorMessage = viewModel.errorMessage {
                            ErrorCard(message: errorMessage)
                        }

                        if viewModel.isLoading {
                            ProgressView("Fetching Weather")
                                .progressViewStyle(.circular)
                                .padding(.top, 48)
                                .tint(.white)
                                .foregroundStyle(.white)
                        } else if let weather = viewModel.weather {
                            CurrentWeatherCard(weather: weather)
                            HourlyForecastCard(hourly: weather.hourly)
                            DailyForecastCard(daily: weather.daily)
                        } else {
                            EmptyStateCard()
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 20)
                }
            }
            .navigationTitle("Weather")
            .task {
                await viewModel.requestLocationWeatherIfPossible()
            }
        }
    }

    private var searchSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Search location", text: $viewModel.searchText)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .padding(14)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                }
                .submitLabel(.search)
                .onSubmit {
                    Task { await viewModel.runSearch() }
                }

            if !viewModel.searchResults.isEmpty {
                VStack(spacing: 8) {
                    ForEach(viewModel.searchResults) { result in
                        Button {
                            Task { await viewModel.select(location: result) }
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(result.name)
                                        .font(.headline)
                                    Text(result.subtitle)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity)
                            .background(Color.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
