import Foundation

@Observable
final class AppDependencies {
    let database: AppDatabase
    let repository: RideRepository
    let weatherService: WeatherService
    let trackingService: TrackingService
    let bleSensorService: BleSensorService
    let healthImportService: HealthImportService
    let exportService: ExportService
    let watchConnectivityService: WatchConnectivityService

    init() throws {
        database = try AppDatabase.makeDefault()
        repository = RideRepository(database: database)
        weatherService = WeatherService()
        trackingService = TrackingService()
        bleSensorService = BleSensorService()
        healthImportService = HealthImportService()
        exportService = ExportService()
        watchConnectivityService = WatchConnectivityService()
    }

    #if DEBUG
    init(database: AppDatabase) {
        self.database = database
        repository = RideRepository(database: database)
        weatherService = WeatherService()
        trackingService = TrackingService()
        bleSensorService = BleSensorService()
        healthImportService = HealthImportService()
        exportService = ExportService()
        watchConnectivityService = WatchConnectivityService()
    }
    #endif
}
