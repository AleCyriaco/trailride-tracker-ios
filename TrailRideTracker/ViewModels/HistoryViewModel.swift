import Foundation

@Observable
final class HistoryViewModel {
    var rides: [Ride] = []
    var searchText: String = ""
    var isLoading = false

    private let deps: AppDependencies

    init(deps: AppDependencies) {
        self.deps = deps
    }

    var filteredRides: [Ride] {
        if searchText.isEmpty {
            return rides
        }
        return rides.filter {
            $0.trailName.localizedCaseInsensitiveContains(searchText)
        }
    }

    func load() {
        isLoading = true
        do {
            rides = try deps.repository.fetchCompletedRides()
        } catch {
            rides = []
        }
        isLoading = false
    }

    func deleteRide(_ ride: Ride) {
        guard let id = ride.id else { return }
        do {
            try deps.repository.deleteRide(id: id)
            rides.removeAll { $0.id == id }
        } catch {
            // silent
        }
    }
}
