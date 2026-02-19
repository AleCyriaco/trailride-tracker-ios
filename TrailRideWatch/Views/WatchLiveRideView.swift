import SwiftUI

struct WatchLiveRideView: View {
    @Bindable var viewModel: WatchRideViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 8) {
                    if viewModel.isTracking {
                        // Active ride metrics
                        metricsSection
                        controlButtons
                    } else {
                        // Idle state
                        VStack(spacing: 12) {
                            Image(systemName: "bicycle")
                                .font(.system(size: 40))
                                .foregroundStyle(.green)
                            Text("TrailRide")
                                .font(.headline)
                            Text("Start a ride on your iPhone")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 20)
                    }
                }
            }
            .navigationTitle("TrailRide")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var metricsSection: some View {
        VStack(spacing: 6) {
            // Distance
            metricRow(
                icon: "location.fill",
                label: "Distance",
                value: RideFormatters.formatDistance(viewModel.distanceMeters),
                color: .green
            )

            // Speed
            metricRow(
                icon: "speedometer",
                label: "Speed",
                value: RideFormatters.formatSpeedKmh(viewModel.currentSpeedMps),
                color: .blue
            )

            // Time
            metricRow(
                icon: "timer",
                label: "Time",
                value: RideFormatters.formatDuration(viewModel.movingTimeSec),
                color: .purple
            )

            // Heart Rate
            metricRow(
                icon: "heart.fill",
                label: "HR",
                value: viewModel.heartRate > 0 ? "\(Int(viewModel.heartRate)) bpm" : "—",
                color: .red
            )

            // Elevation
            metricRow(
                icon: "arrow.up.right",
                label: "Elev. Gain",
                value: RideFormatters.formatElevation(viewModel.elevationGain),
                color: .teal
            )
        }
    }

    private func metricRow(icon: String, label: String, value: String, color: Color) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(color)
                .frame(width: 16)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.caption.bold())
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 6))
    }

    private var controlButtons: some View {
        HStack(spacing: 8) {
            if viewModel.isPaused {
                Button {
                    viewModel.sendCommand("resume")
                } label: {
                    Image(systemName: "play.fill")
                        .foregroundStyle(.green)
                }

                Button {
                    viewModel.sendCommand("stop")
                } label: {
                    Image(systemName: "stop.fill")
                        .foregroundStyle(.red)
                }
            } else {
                Button {
                    viewModel.sendCommand("pause")
                } label: {
                    Image(systemName: "pause.fill")
                        .foregroundStyle(.orange)
                }

                Button {
                    viewModel.sendCommand("stop")
                } label: {
                    Image(systemName: "stop.fill")
                        .foregroundStyle(.red)
                }
            }
        }
        .padding(.top, 4)
    }
}
