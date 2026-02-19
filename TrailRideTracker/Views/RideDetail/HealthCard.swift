import SwiftUI

struct HealthCard: View {
    let summary: HealthSummary?

    var body: some View {
        if let s = summary {
            VStack(alignment: .leading, spacing: 12) {
                Label("Health", systemImage: "heart.fill")
                    .font(.headline)
                    .foregroundStyle(.red)

                healthGrid(s)

                zonesSection(s)
            }
            .padding()
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        }
    }

    @ViewBuilder
    private func healthGrid(_ s: HealthSummary) -> some View {
        let columns = [GridItem(.flexible()), GridItem(.flexible())]
        let avgHrText: String = s.avgHr.map { "\(Int($0)) bpm" } ?? "—"
        let maxHrText: String = s.maxHr.map { "\(Int($0)) bpm" } ?? "—"
        let calText: String = s.calories.map { "\(Int($0)) kcal" } ?? "—"

        LazyVGrid(columns: columns, spacing: 10) {
            healthRow("Avg HR", avgHrText)
            healthRow("Max HR", maxHrText)
            healthRow("Calories", calText)
            healthRow("Source", s.dataSource)
        }
    }

    @ViewBuilder
    private func zonesSection(_ s: HealthSummary) -> some View {
        let total: Int = s.zoneZ1Sec + s.zoneZ2Sec + s.zoneZ3Sec + s.zoneZ4Sec + s.zoneZ5Sec

        VStack(alignment: .leading, spacing: 6) {
            Text("HR Zones")
                .font(.caption)
                .foregroundStyle(.secondary)
            zoneBar("Z1", seconds: s.zoneZ1Sec, total: total, color: .green)
            zoneBar("Z2", seconds: s.zoneZ2Sec, total: total, color: .yellow)
            zoneBar("Z3", seconds: s.zoneZ3Sec, total: total, color: .orange)
            zoneBar("Z4", seconds: s.zoneZ4Sec, total: total, color: .red)
            zoneBar("Z5", seconds: s.zoneZ5Sec, total: total, color: .purple)
        }
    }

    private func healthRow(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.subheadline.bold())
        }
    }

    private func zoneBar(_ zone: String, seconds: Int, total: Int, color: Color) -> some View {
        let fraction: CGFloat = total > 0 ? CGFloat(seconds) / CGFloat(total) : 0

        return HStack(spacing: 6) {
            Text(zone)
                .font(.caption2.bold())
                .frame(width: 24)
            GeometryReader { geo in
                RoundedRectangle(cornerRadius: 3)
                    .fill(color)
                    .frame(width: geo.size.width * fraction)
            }
            .frame(height: 12)
            Text(RideFormatters.formatDuration(seconds))
                .font(.caption2)
                .foregroundStyle(.secondary)
                .frame(width: 50, alignment: .trailing)
        }
    }
}
