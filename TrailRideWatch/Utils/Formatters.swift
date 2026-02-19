import Foundation

enum RideFormatters {
    /// Format seconds into "H:MM:SS" or "M:SS".
    static func formatDuration(_ totalSeconds: Int) -> String {
        let h = totalSeconds / 3600
        let m = (totalSeconds % 3600) / 60
        let s = totalSeconds % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%d:%02d", m, s)
    }

    /// Format meters as "12.45 km" or "450 m".
    static func formatDistance(_ meters: Double) -> String {
        if meters >= 1000 {
            return String(format: "%.2f km", meters / 1000)
        }
        return String(format: "%.0f m", meters)
    }

    /// Format m/s to "42.5 km/h".
    static func formatSpeedKmh(_ mps: Double) -> String {
        String(format: "%.1f km/h", mps * 3.6)
    }

    /// Format elevation in meters.
    static func formatElevation(_ meters: Double) -> String {
        String(format: "%.0f m", meters)
    }

    /// Format a Date into "dd/MM/yyyy HH:mm".
    static func formatDateTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy HH:mm"
        return formatter.string(from: date)
    }

    /// Convert millisecond epoch to Date.
    static func dateFromMs(_ ms: Int64) -> Date {
        Date(timeIntervalSince1970: Double(ms) / 1000)
    }
}
