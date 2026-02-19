import SwiftUI

@main
struct TrailRideWatchApp: App {
    @State private var rideVM = WatchRideViewModel()

    var body: some Scene {
        WindowGroup {
            WatchLiveRideView(viewModel: rideVM)
        }
    }
}
