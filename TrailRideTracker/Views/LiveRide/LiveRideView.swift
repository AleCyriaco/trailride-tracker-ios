import SwiftUI
import MapKit

struct LiveRideView: View {
    @Environment(AppDependencies.self) private var deps
    @State private var viewModel: LiveRideViewModel?
    @State private var healthVM: LiveHealthViewModel?

    var body: some View {
        NavigationStack {
            if let vm = viewModel, let hvm = healthVM {
                liveContent(vm: vm, hvm: hvm)
                    .navigationTitle("TrailRide")
                    .navigationBarTitleDisplayMode(.inline)
            } else {
                ProgressView()
                    .onAppear { initialize() }
            }
        }
    }

    private func initialize() {
        guard viewModel == nil else { return }
        viewModel = LiveRideViewModel(deps: deps)
        healthVM = LiveHealthViewModel(deps: deps)
    }

    @ViewBuilder
    private func liveContent(vm: LiveRideViewModel, hvm: LiveHealthViewModel) -> some View {
        VStack(spacing: 0) {
            // Map
            Map(position: .constant(vm.mapCameraPosition)) {
                UserAnnotation()
                if vm.route.count >= 2 {
                    MapPolyline(coordinates: vm.route)
                        .stroke(.green, lineWidth: 4)
                }
            }
            .frame(height: 300)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 24)

            ScrollView {
                VStack(spacing: 20) {
                    // Trail name input (only when not tracking)
                    if !vm.isTracking {
                        HStack {
                            Image(systemName: "mountain.2")
                                .font(.title3)
                                .foregroundStyle(.green)
                            TextField("Trail name (optional)", text: Bindable(vm).trailName)
                                .textFieldStyle(.roundedBorder)
                                .font(.body)
                        }
                        .padding(.horizontal)
                    }

                    // Controls
                    RideControlsView(
                        isTracking: vm.isTracking,
                        isPaused: vm.isPaused,
                        onStart: {
                            vm.start()
                            hvm.startPolling(rideStart: Date())
                        },
                        onPause: { vm.pause() },
                        onResume: { vm.resume() },
                        onStop: {
                            vm.stop()
                            hvm.stopPolling()
                        }
                    )
                    .padding(.horizontal)

                    // Metrics grid
                    MetricsGridView(metrics: vm.metrics, health: hvm.snapshot)
                        .padding(.horizontal)

                    // BLE sensor panel
                    BLESensorPanelView()
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                }
            }
        }
    }
}
