import Foundation
import GRDB

enum SensorType: String, Codable, DatabaseValueConvertible {
    case hr
    case cadence
    case power
}

struct SensorDevice: Identifiable, Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "sensorDevices"

    var id: Int64?
    var deviceId: String
    var name: String?
    var sensorType: SensorType
    var lastSeenTs: Int64

    enum Columns: String, ColumnExpression {
        case id, deviceId, name, sensorType, lastSeenTs
    }

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}
