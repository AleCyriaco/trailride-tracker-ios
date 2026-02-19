import SwiftUI
import Charts

struct ElevationChartView: View {
    let trackPoints: [TrackPoint]

    var body: some View {
        let points = trackPoints.filter { $0.altitude != nil }
        guard !points.isEmpty else { return AnyView(EmptyView()) }

        return AnyView(
            VStack(alignment: .leading, spacing: 8) {
                Label("Elevation Profile", systemImage: "mountain.2")
                    .font(.headline)
                    .foregroundStyle(.teal)

                Chart {
                    ForEach(Array(points.enumerated()), id: \.offset) { index, point in
                        LineMark(
                            x: .value("Distance", cumulativeDistance(upTo: index)),
                            y: .value("Elevation", point.altitude ?? 0)
                        )
                        .foregroundStyle(
                            .linearGradient(
                                colors: [.green, .teal],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .interpolationMethod(.catmullRom)

                        AreaMark(
                            x: .value("Distance", cumulativeDistance(upTo: index)),
                            y: .value("Elevation", point.altitude ?? 0)
                        )
                        .foregroundStyle(
                            .linearGradient(
                                colors: [.green.opacity(0.3), .teal.opacity(0.1)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .interpolationMethod(.catmullRom)
                    }
                }
                .frame(height: 180)
                .chartXAxisLabel("Distance (km)")
                .chartYAxisLabel("Elevation (m)")
            }
            .padding()
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        )
    }

    private func cumulativeDistance(upTo index: Int) -> Double {
        var total: Double = 0
        for i in 0...index {
            total += trackPoints[i].segmentDistance
        }
        return total / 1000 // km
    }
}
