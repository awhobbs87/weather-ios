import SwiftUI

struct CurrentWeatherCard: View {
    let weather: WeatherPayload

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(weather.location.name)
                        .font(.title2.weight(.semibold))
                    Text(WeatherIcon.description(for: weather.current.weatherCode))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: WeatherIcon.symbolName(for: weather.current.weatherCode, isDay: weather.current.isDay))
                    .font(.system(size: 42))
                    .foregroundStyle(.yellow)
            }

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(Int(weather.current.temperature.rounded()))")
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                Text("°")
                    .font(.system(size: 36, weight: .semibold, design: .rounded))
            }

            HStack {
                MetricChip(title: "Feels", value: "\(Int(weather.current.apparentTemperature.rounded()))°")
                MetricChip(title: "Humidity", value: "\(weather.current.humidity)%")
                MetricChip(title: "Wind", value: "\(Int(weather.current.windSpeed.rounded())) km/h")
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
