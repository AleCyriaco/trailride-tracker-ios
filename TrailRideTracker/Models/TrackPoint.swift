import Foundation
import GRDB

struct TrackPoint: Identifiable, Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "trackPoints"

    var id: Int64?
    var rideId: Int64
    var ts: Int64
    var lat: Double
    var lon: Double
    var altitude: Double?
    var accuracy: Double?
    var speed: Double?
    var segmentDistance: Double

    enum Columns: String, ColumnExpression {
        case id, rideId, ts, lat, lon, altitude, accuracy, speed, segmentDistance
    }

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }

    static let ride = belongsTo(Ride.self)
}
