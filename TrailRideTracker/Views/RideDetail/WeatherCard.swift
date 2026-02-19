import SwiftUI

struct WeatherCard: View {
    let snapshots: [WeatherSnapshot]

    var body: some View {
        if !snapshots.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Label("Weather", systemImage: "cloud.sun")
                    .font(.headline)
                    .foregroundStyle(.blue)

                ForEach(Array(snapshots.enumerated()), id: \.offset) { index, snap in
                    HStack {
                        Image(systemName: WeatherCodeMapper.sfSymbol(for: snap.weatherCode))
                            .font(.title2)
                            .foregroundStyle(.blue)
                            .frame(width: 40)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(index == 0 ? "Start" : "End")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if let temp = snap.temperatureC {
                                Text(String(format: "%.1f\u{00B0}C", temp))
                                    .font(.subheadline.bold())
                            }
                        }

                        Spacer()

                        if let wind = snap.windspeedKmh {
                            Label(String(format: "%.0f km/h", wind), systemImage: "wind")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .padding()
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        }
    }
}
