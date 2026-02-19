import Foundation
import GRDB

struct WeatherSnapshot: Identifiable, Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "weatherSnapshots"

    var id: Int64?
    var rideId: Int64
    var ts: Int64
    var temperatureC: Double?
    var windspeedKmh: Double?
    var weatherCode: Int
    var source: String

    enum Columns: String, ColumnExpression {
        case id, rideId, ts, temperatureC, windspeedKmh, weatherCode, source
    }

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }

    static let ride = belongsTo(Ride.self)
}
