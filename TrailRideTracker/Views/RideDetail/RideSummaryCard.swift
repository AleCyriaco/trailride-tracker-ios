import SwiftUI

struct RideSummaryCard: View {
    let ride: Ride

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Summary", systemImage: "chart.bar")
                .font(.headline)
                .foregroundStyle(Color(red: 0.18, green: 0.49, blue: 0.20))

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                summaryRow("Distance", RideFormatters.formatDistance(ride.distanceMeters))
                summaryRow("Moving Time", RideFormatters.formatDuration(ride.movingTimeSec))
                summaryRow("Total Time", RideFormatters.formatDuration(ride.totalTimeSec))
                summaryRow("Stopped Time", RideFormatters.formatDuration(ride.stoppedTimeSec))
                summaryRow("Avg Speed", RideFormatters.formatSpeedKmh(ride.avgSpeedMps))
                summaryRow("Max Speed", RideFormatters.formatSpeedKmh(ride.maxSpeedMps))
                summaryRow("Elev. Gain", RideFormatters.formatElevation(ride.elevationGainMeters))
                summaryRow("Elev. Loss", RideFormatters.formatElevation(ride.elevationLossMeters))
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private func summaryRow(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline.bold())
        }
    }
}
