import Foundation
import GRDB

struct HealthSample: Identifiable, Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "healthSamples"

    var id: Int64?
    var rideId: Int64
    var ts: Int64
    var sampleType: String
    var value: Double
    var unit: String?
    var source: String

    enum Columns: String, ColumnExpression {
        case id, rideId, ts, sampleType, value, unit, source
    }

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }

    static let ride = belongsTo(Ride.self)
}
