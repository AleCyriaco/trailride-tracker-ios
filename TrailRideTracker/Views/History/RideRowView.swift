import SwiftUI

struct RideRowView: View {
    let ride: Ride

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(ride.trailName)
                    .font(.headline)
                Spacer()
                Text(RideFormatters.formatDateTime(
                    RideFormatters.dateFromMs(ride.startTs)
                ))
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            HStack(spacing: 16) {
                Label(
                    RideFormatters.formatDistance(ride.distanceMeters),
                    systemImage: "location.fill"
                )
                .font(.subheadline)
                .foregroundStyle(.green)

                Label(
                    RideFormatters.formatDuration(ride.movingTimeSec),
                    systemImage: "timer"
                )
                .font(.subheadline)
                .foregroundStyle(.purple)

                Label(
                    RideFormatters.formatSpeedKmh(ride.avgSpeedMps),
                    systemImage: "speedometer"
                )
                .font(.subheadline)
                .foregroundStyle(.blue)
            }
        }
        .padding(.vertical, 4)
    }
}
