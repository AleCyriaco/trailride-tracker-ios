import Foundation
import GRDB

struct SensorSample: Identifiable, Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "sensorSamples"

    var id: Int64?
    var rideId: Int64
    var ts: Int64
    var sensorType: SensorType
    var value: Double
    var unit: String
    var deviceId: String

    enum Columns: String, ColumnExpression {
        case id, rideId, ts, sensorType, value, unit, deviceId
    }

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }

    static let ride = belongsTo(Ride.self)
}
