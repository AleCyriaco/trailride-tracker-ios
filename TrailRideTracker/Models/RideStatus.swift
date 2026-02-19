import Foundation
import GRDB

enum RideStatus: String, Codable, DatabaseValueConvertible {
    case inProgress = "in_progress"
    case paused = "paused"
    case completed = "completed"
}
