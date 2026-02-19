import SwiftUI

@main
struct TrailRideTrackerApp: App {
    @State private var deps: AppDependencies?
    @State private var loadError: String?

    var body: some Scene {
        WindowGroup {
            if let deps {
                ContentView()
                    .environment(deps)
            } else if let loadError {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundStyle(.red)
                    Text("Failed to initialize")
                        .font(.headline)
                    Text(loadError)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()
            } else {
                ProgressView("Loading...")
                    .task {
                        do {
                            deps = try AppDependencies()
                        } catch {
                            loadError = error.localizedDescription
                        }
                    }
            }
        }
    }
}
