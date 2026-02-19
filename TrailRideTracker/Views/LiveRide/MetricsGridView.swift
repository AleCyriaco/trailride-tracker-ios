import SwiftUI

struct MetricsGridView: View {
    let metrics: RideMetrics
    let health: LiveHealthSnapshot

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            // GPS Metrics
            metricCard(
                icon: "location.fill",
                label: "Distance",
                value: RideFormatters.formatDistance(metrics.distanceMeters),
                color: .green
            )
            metricCard(
                icon: "speedometer",
                label: "Speed",
                value: RideFormatters.formatSpeedKmh(metrics.currentSpeedMps),
                color: .blue
            )
            metricCard(
                icon: "gauge.with.dots.needle.33percent",
                label: "Avg Speed",
                value: RideFormatters.formatSpeedKmh(metrics.avgSpeedMps),
                color: .blue
            )
            metricCard(
                icon: "gauge.with.dots.needle.67percent",
                label: "Max Speed",
                value: RideFormatters.formatSpeedKmh(metrics.maxSpeedMps),
                color: .orange
            )
            metricCard(
                icon: "timer",
                label: "Moving Time",
                value: RideFormatters.formatDuration(metrics.movingTimeSec),
                color: .purple
            )
            metricCard(
                icon: "pause.circle",
                label: "Stopped",
                value: RideFormatters.formatDuration(metrics.stoppedTimeSec),
                color: .gray
            )
            metricCard(
                icon: "arrow.up.right",
                label: "Elev. Gain",
                value: RideFormatters.formatElevation(metrics.elevationGainMeters),
                color: .red
            )
            metricCard(
                icon: "arrow.down.right",
                label: "Elev. Loss",
                value: RideFormatters.formatElevation(metrics.elevationLossMeters),
                color: .teal
            )

            // Health Metrics
            metricCard(
                icon: "heart.fill",
                label: "Heart Rate",
                value: health.currentHr > 0 ? "\(Int(health.currentHr)) bpm" : "—",
                color: .red
            )
            metricCard(
                icon: "heart",
                label: "Avg HR",
                value: health.avgHr > 0 ? "\(Int(health.avgHr)) bpm" : "—",
                color: .pink
            )
            metricCard(
                icon: "heart.circle",
                label: "Max HR",
                value: health.maxHr > 0 ? "\(Int(health.maxHr)) bpm" : "—",
                color: .red
            )
            metricCard(
                icon: "flame.fill",
                label: "Calories",
                value: health.calories > 0 ? "\(Int(health.calories)) kcal" : "—",
                color: .orange
            )
        }
    }

    private func metricCard(icon: String, label: String, value: String, color: Color) -> some View {
        VStack(spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(color)
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text(value)
                .font(.title3.bold())
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
    }
}
