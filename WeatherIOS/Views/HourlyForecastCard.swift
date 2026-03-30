import SwiftUI

struct HourlyForecastCard: View {
    let hourly: [HourlyForecast]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("48-Hour Forecast")
                .font(.headline)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(hourly.prefix(24)) { hour in
                        VStack(spacing: 10) {
                            Text(hour.time, format: .dateTime.hour(.defaultDigits(amPM: .abbreviated)))
                                .font(.caption.weight(.medium))
                            Image(systemName: WeatherIcon.symbolName(for: hour.weatherCode))
                                .foregroundStyle(.white)
                            Text("\(Int(hour.temperature.rounded()))°")
                                .font(.headline)
                            Text("\(hour.precipitationProbability)%")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 12)
                        .frame(width: 72)
                        .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
