import SwiftUI
import MapKit

struct RideDetailView: View {
    @Environment(AppDependencies.self) private var deps
    @State private var viewModel: RideDetailViewModel?
    @State private var isRenaming = false
    @State private var editedName = ""
    let rideId: Int64

    var body: some View {
        Group {
            if let vm = viewModel, let detail = vm.detail {
                detailContent(detail: detail, vm: vm)
            } else if viewModel?.isLoading == true {
                ProgressView()
            } else {
                ContentUnavailableView("Ride not found", systemImage: "exclamationmark.triangle")
            }
        }
        .navigationTitle(viewModel?.detail?.ride.trailName ?? "Ride Detail")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    editedName = viewModel?.detail?.ride.trailName ?? ""
                    isRenaming = true
                } label: {
                    Image(systemName: "pencil")
                }
            }
        }
        .alert("Rename Trail", isPresented: $isRenaming) {
            TextField("Trail name", text: $editedName)
            Button("Save") {
                viewModel?.renameTrail(editedName)
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Enter a new name for this trail.")
        }
        .onAppear {
            if viewModel == nil {
                viewModel = RideDetailViewModel(deps: deps, rideId: rideId)
            }
            viewModel?.load()
        }
    }

    @ViewBuilder
    private func detailContent(detail: RideDetail, vm: RideDetailViewModel) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                // Map with route
                if detail.trackPoints.count >= 2 {
                    Map {
                        MapPolyline(
                            coordinates: detail.trackPoints.map {
                                CLLocationCoordinate2D(latitude: $0.lat, longitude: $0.lon)
                            }
                        )
                        .stroke(.green, lineWidth: 3)
                    }
                    .frame(height: 250)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                RideSummaryCard(ride: detail.ride)
                ElevationChartView(trackPoints: detail.trackPoints)
                HeartRateChartView(samples: detail.healthSamples.filter { $0.sampleType == "hr" })
                WeatherCard(snapshots: detail.weatherSnapshots)
                HealthCard(summary: detail.healthSummary)
                ExportCard(vm: vm)
            }
            .padding()
        }
    }
}
