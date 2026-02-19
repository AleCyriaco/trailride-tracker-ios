import SwiftUI

struct CompareView: View {
    @Environment(AppDependencies.self) private var deps
    @State private var viewModel: CompareViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    compareContent(vm: vm)
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Compare")
            .onAppear {
                if viewModel == nil {
                    viewModel = CompareViewModel(deps: deps)
                }
                viewModel?.load()
            }
        }
    }

    @ViewBuilder
    private func compareContent(vm: CompareViewModel) -> some View {
        VStack(spacing: 12) {
            // Ride A picker
            Picker("Ride A", selection: Bindable(vm).selectedRideA) {
                Text("Select ride").tag(nil as Int64?)
                ForEach(vm.rides) { ride in
                    Text("\(ride.trailName) — \(RideFormatters.formatDateTime(RideFormatters.dateFromMs(ride.startTs)))")
                        .tag(ride.id as Int64?)
                }
            }
            .pickerStyle(.menu)
            .onChange(of: vm.selectedRideA) { _, _ in vm.updateSelections() }

            // Ride B picker
            Picker("Ride B", selection: Bindable(vm).selectedRideB) {
                Text("Select ride").tag(nil as Int64?)
                ForEach(vm.rides) { ride in
                    Text("\(ride.trailName) — \(RideFormatters.formatDateTime(RideFormatters.dateFromMs(ride.startTs)))")
                        .tag(ride.id as Int64?)
                }
            }
            .pickerStyle(.menu)
            .onChange(of: vm.selectedRideB) { _, _ in vm.updateSelections() }

            if let a = vm.rideA, let b = vm.rideB {
                // Legend
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Circle().fill(AppTheme.primaryGreen).frame(width: 10, height: 10)
                        Text(a.trailName).font(.caption).lineLimit(1)
                    }
                    HStack(spacing: 4) {
                        Circle().fill(.blue).frame(width: 10, height: 10)
                        Text(b.trailName).font(.caption).lineLimit(1)
                    }
                }
                .padding(.horizontal)

                ScrollView {
                    VStack(spacing: 20) {
                        compareBarRow(
                            label: "Distance",
                            valueA: a.distanceMeters,
                            valueB: b.distanceMeters,
                            formattedA: RideFormatters.formatDistance(a.distanceMeters),
                            formattedB: RideFormatters.formatDistance(b.distanceMeters)
                        )
                        compareBarRow(
                            label: "Moving Time",
                            valueA: Double(a.movingTimeSec),
                            valueB: Double(b.movingTimeSec),
                            formattedA: RideFormatters.formatDuration(a.movingTimeSec),
                            formattedB: RideFormatters.formatDuration(b.movingTimeSec)
                        )
                        compareBarRow(
                            label: "Avg Speed",
                            valueA: a.avgSpeedMps * 3.6,
                            valueB: b.avgSpeedMps * 3.6,
                            formattedA: RideFormatters.formatSpeedKmh(a.avgSpeedMps),
                            formattedB: RideFormatters.formatSpeedKmh(b.avgSpeedMps)
                        )
                        compareBarRow(
                            label: "Max Speed",
                            valueA: a.maxSpeedMps * 3.6,
                            valueB: b.maxSpeedMps * 3.6,
                            formattedA: RideFormatters.formatSpeedKmh(a.maxSpeedMps),
                            formattedB: RideFormatters.formatSpeedKmh(b.maxSpeedMps)
                        )
                        compareBarRow(
                            label: "Elev. Gain",
                            valueA: a.elevationGainMeters,
                            valueB: b.elevationGainMeters,
                            formattedA: RideFormatters.formatElevation(a.elevationGainMeters),
                            formattedB: RideFormatters.formatElevation(b.elevationGainMeters)
                        )
                        compareBarRow(
                            label: "Elev. Loss",
                            valueA: a.elevationLossMeters,
                            valueB: b.elevationLossMeters,
                            formattedA: RideFormatters.formatElevation(a.elevationLossMeters),
                            formattedB: RideFormatters.formatElevation(b.elevationLossMeters)
                        )
                        compareBarRow(
                            label: "Total Time",
                            valueA: Double(a.totalTimeSec),
                            valueB: Double(b.totalTimeSec),
                            formattedA: RideFormatters.formatDuration(a.totalTimeSec),
                            formattedB: RideFormatters.formatDuration(b.totalTimeSec)
                        )
                        compareBarRow(
                            label: "Stopped Time",
                            valueA: Double(a.stoppedTimeSec),
                            valueB: Double(b.stoppedTimeSec),
                            formattedA: RideFormatters.formatDuration(a.stoppedTimeSec),
                            formattedB: RideFormatters.formatDuration(b.stoppedTimeSec)
                        )
                    }
                    .padding()
                }
            } else {
                ContentUnavailableView(
                    "Select Two Rides",
                    systemImage: "chart.bar.xaxis",
                    description: Text("Pick two completed rides above to compare their stats.")
                )
            }

            Spacer()
        }
        .padding(.horizontal)
    }

    @ViewBuilder
    private func compareBarRow(
        label: String,
        valueA: Double,
        valueB: Double,
        formattedA: String,
        formattedB: String
    ) -> some View {
        let maxVal = max(valueA, valueB, 0.001)

        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)

            // Bar A
            HStack(spacing: 8) {
                GeometryReader { geo in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppTheme.primaryGreen)
                        .frame(width: geo.size.width * CGFloat(valueA / maxVal))
                }
                .frame(height: 22)

                Text(formattedA)
                    .font(.caption.monospacedDigit().bold())
                    .frame(width: 80, alignment: .trailing)
            }

            // Bar B
            HStack(spacing: 8) {
                GeometryReader { geo in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.blue)
                        .frame(width: geo.size.width * CGFloat(valueB / maxVal))
                }
                .frame(height: 22)

                Text(formattedB)
                    .font(.caption.monospacedDigit().bold())
                    .frame(width: 80, alignment: .trailing)
            }
        }
    }
}
