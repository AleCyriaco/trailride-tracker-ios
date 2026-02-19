import Foundation

@Observable
final class CompareViewModel {
    var rides: [Ride] = []
    var selectedRideA: Int64?
    var selectedRideB: Int64?
    var rideA: Ride?
    var rideB: Ride?

    private let deps: AppDependencies

    init(deps: AppDependencies) {
        self.deps = deps
    }

    func load() {
        rides = (try? deps.repository.fetchCompletedRides()) ?? []
        updateSelections()
    }

    func updateSelections() {
        rideA = selectedRideA.flatMap { id in rides.first { $0.id == id } }
        rideB = selectedRideB.flatMap { id in rides.first { $0.id == id } }
    }
}
