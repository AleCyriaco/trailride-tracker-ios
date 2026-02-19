import SwiftUI
import Charts

struct HeartRateChartView: View {
    let samples: [HealthSample]

    var body: some View {
        guard !samples.isEmpty else { return AnyView(EmptyView()) }

        return AnyView(
            VStack(alignment: .leading, spacing: 8) {
                Label("Heart Rate", systemImage: "heart.fill")
                    .font(.headline)
                    .foregroundStyle(.red)

                Chart {
                    ForEach(Array(samples.enumerated()), id: \.offset) { index, sample in
                        LineMark(
                            x: .value("Time", index),
                            y: .value("HR", sample.value)
                        )
                        .foregroundStyle(.red)
                        .interpolationMethod(.catmullRom)

                        AreaMark(
                            x: .value("Time", index),
                            y: .value("HR", sample.value)
                        )
                        .foregroundStyle(
                            .linearGradient(
                                colors: [.red.opacity(0.3), .red.opacity(0.05)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .interpolationMethod(.catmullRom)
                    }

                    // Zone lines
                    RuleMark(y: .value("Z2", 190 * 0.6))
                        .foregroundStyle(.green.opacity(0.5))
                        .lineStyle(StrokeStyle(dash: [5, 5]))
                    RuleMark(y: .value("Z4", 190 * 0.8))
                        .foregroundStyle(.orange.opacity(0.5))
                        .lineStyle(StrokeStyle(dash: [5, 5]))
                    RuleMark(y: .value("Z5", 190 * 0.9))
                        .foregroundStyle(.red.opacity(0.5))
                        .lineStyle(StrokeStyle(dash: [5, 5]))
                }
                .frame(height: 180)
                .chartYAxisLabel("BPM")
            }
            .padding()
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        )
    }
}
