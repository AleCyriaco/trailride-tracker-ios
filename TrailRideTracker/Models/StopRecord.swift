import Foundation
import GRDB

struct StopRecord: Identifiable, Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "stops"

    var id: Int64?
    var rideId: Int64
    var startTs: Int64
    var endTs: Int64?
    var lat: Double?
    var lon: Double?

    enum Columns: String, ColumnExpression {
        case id, rideId, startTs, endTs, lat, lon
    }

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }

    static let ride = belongsTo(Ride.self)
}
