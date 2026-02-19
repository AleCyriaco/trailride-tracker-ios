import Foundation
import GRDB

struct AppSetting: Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "appSettings"

    var key: String
    var value: String

    enum Columns: String, ColumnExpression {
        case key, value
    }
}
