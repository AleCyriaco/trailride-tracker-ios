import Foundation
import GRDB

struct HealthSummary: Identifiable, Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "healthSummaries"

    var id: Int64?
    var rideId: Int64
    var dataSource: String
    var avgHr: Double?
    var maxHr: Double?
    var calories: Double?
    var zoneZ1Sec: Int
    var zoneZ2Sec: Int
    var zoneZ3Sec: Int
    var zoneZ4Sec: Int
    var zoneZ5Sec: Int

    enum Columns: String, ColumnExpression {
        case id, rideId, dataSource, avgHr, maxHr, calories
        case zoneZ1Sec, zoneZ2Sec, zoneZ3Sec, zoneZ4Sec, zoneZ5Sec
    }

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }

    static let ride = belongsTo(Ride.self)
}
