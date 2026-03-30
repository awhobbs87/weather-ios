import SwiftUI

struct DailyForecastCard: View {
    let daily: [DailyForecast]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("10-Day Forecast")
                .font(.headline)

            ForEach(daily) { day in
                HStack {
                    Text(day.date, format: .dateTime.weekday(.abbreviated).day())
                        .frame(width: 72, alignment: .leading)

                    Image(systemName: WeatherIcon.symbolName(for: day.weatherCode))
                        .frame(width: 24)

                    Text("\(day.precipitationProbability)%")
                        .foregroundStyle(.secondary)
                        .frame(width: 48)

                    Spacer()

                    Text("\(Int(day.temperatureMin.rounded()))°")
                        .foregroundStyle(.secondary)
                    Text("\(Int(day.temperatureMax.rounded()))°")
                        .fontWeight(.semibold)
                }
                .font(.subheadline)
                .padding(.vertical, 6)

                if day.id != daily.last?.id {
                    Divider().overlay(Color.white.opacity(0.15))
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
