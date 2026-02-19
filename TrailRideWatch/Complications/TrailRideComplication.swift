import WidgetKit
import SwiftUI

struct TrailRideComplication: Widget {
    let kind: String = "TrailRideComplication"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TrailRideTimelineProvider()) { entry in
            TrailRideComplicationView(entry: entry)
        }
        .configurationDisplayName("TrailRide")
        .description("Quick launch TrailRide Tracker")
        .supportedFamilies([
            .accessoryCircular,
            .accessoryCorner,
            .accessoryInline
        ])
    }
}

struct TrailRideTimelineEntry: TimelineEntry {
    let date: Date
}

struct TrailRideTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> TrailRideTimelineEntry {
        TrailRideTimelineEntry(date: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (TrailRideTimelineEntry) -> Void) {
        completion(TrailRideTimelineEntry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TrailRideTimelineEntry>) -> Void) {
        let entry = TrailRideTimelineEntry(date: Date())
        let timeline = Timeline(entries: [entry], policy: .atEnd)
        completion(timeline)
    }
}

struct TrailRideComplicationView: View {
    var entry: TrailRideTimelineEntry

    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: "bicycle")
                    .font(.title3)
                    .foregroundStyle(.green)
            }
        case .accessoryCorner:
            Image(systemName: "bicycle")
                .font(.title3)
                .foregroundStyle(.green)
                .widgetLabel {
                    Text("TrailRide")
                }
        case .accessoryInline:
            Label("TrailRide", systemImage: "bicycle")
        default:
            Image(systemName: "bicycle")
        }
    }
}
