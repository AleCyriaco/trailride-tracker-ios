import SwiftUI

enum AppTheme {
    // Primary green: #2E7D32
    static let primaryGreen = Color(red: 0.18, green: 0.49, blue: 0.20)

    // Metric card accent colors
    static let distance = Color.green
    static let speed = Color.blue
    static let time = Color.purple
    static let elevation = Color.teal
    static let heartRate = Color.red
    static let calories = Color.orange
    static let power = Color.yellow
    static let cadence = Color.cyan
    static let stopped = Color.gray

    // Background
    #if os(iOS)
    static let cardBackground = Color(.systemBackground)
    #else
    static let cardBackground = Color.black
    #endif
}
