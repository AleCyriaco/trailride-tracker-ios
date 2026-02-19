import Foundation

@Observable
final class RideDetailViewModel {
    var detail: RideDetail?
    var isLoading = false

    private let deps: AppDependencies
    let rideId: Int64

    init(deps: AppDependencies, rideId: Int64) {
        self.deps = deps
        self.rideId = rideId
    }

    func load() {
        isLoading = true
        do {
            detail = try deps.repository.fetchRideDetail(id: rideId)
        } catch {
            detail = nil
        }
        isLoading = false
    }

    func renameTrail(_ newName: String) {
        guard var ride = detail?.ride,
              !newName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        ride.trailName = newName.trimmingCharacters(in: .whitespaces)
        try? deps.repository.updateRide(ride)
        detail?.ride = ride
    }

    func exportGPX() -> URL? {
        guard let detail else { return nil }
        return deps.exportService.generateGPX(detail: detail)
    }

    func exportGeoJSON() -> URL? {
        guard let detail else { return nil }
        return deps.exportService.generateGeoJSON(detail: detail)
    }
}
