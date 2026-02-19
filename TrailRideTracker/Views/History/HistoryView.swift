import SwiftUI

struct HistoryView: View {
    @Environment(AppDependencies.self) private var deps
    @State private var viewModel: HistoryViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    historyList(vm: vm)
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("History")
            .onAppear {
                if viewModel == nil {
                    viewModel = HistoryViewModel(deps: deps)
                }
                viewModel?.load()
            }
        }
    }

    @ViewBuilder
    private func historyList(vm: HistoryViewModel) -> some View {
        List {
            ForEach(vm.filteredRides) { ride in
                NavigationLink(value: ride) {
                    RideRowView(ride: ride)
                }
            }
            .onDelete { indexSet in
                for i in indexSet {
                    let ride = vm.filteredRides[i]
                    vm.deleteRide(ride)
                }
            }
        }
        .searchable(text: Bindable(vm).searchText, prompt: "Search trails")
        .overlay {
            if vm.filteredRides.isEmpty && !vm.isLoading {
                ContentUnavailableView(
                    "No Rides Yet",
                    systemImage: "bicycle",
                    description: Text("Start your first ride from the Ride tab.")
                )
            }
        }
        .navigationDestination(for: Ride.self) { ride in
            if let id = ride.id {
                RideDetailView(rideId: id)
            }
        }
    }
}
