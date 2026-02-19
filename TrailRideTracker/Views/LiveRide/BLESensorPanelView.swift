import SwiftUI

struct BLESensorPanelView: View {
    @Environment(AppDependencies.self) private var deps
    @State private var isExpanded = false
    @State private var viewModel: SensorPanelViewModel?

    var body: some View {
        DisclosureGroup("BLE Sensors", isExpanded: $isExpanded) {
            if let vm = viewModel {
                sensorContent(vm: vm)
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
        .onChange(of: isExpanded) { _, expanded in
            if expanded {
                if viewModel == nil {
                    viewModel = SensorPanelViewModel(deps: deps)
                }
                viewModel?.startScan()
            } else {
                viewModel?.stopScan()
            }
        }
    }

    @ViewBuilder
    private func sensorContent(vm: SensorPanelViewModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if vm.isScanning {
                HStack {
                    ProgressView()
                        .scaleEffect(0.8)
                    Text("Scanning...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            ForEach(vm.discoveredDevices, id: \.identifier) { device in
                HStack {
                    Image(systemName: "antenna.radiowaves.left.and.right")
                        .foregroundStyle(.blue)
                    VStack(alignment: .leading) {
                        Text(device.name ?? "Unknown Sensor")
                            .font(.subheadline.bold())
                        Text(device.identifier.uuidString.prefix(8))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if vm.connectedIds.contains(device.identifier) {
                        Text("Connected")
                            .font(.caption)
                            .foregroundStyle(.green)
                    } else {
                        Button("Connect") {
                            vm.connect(to: device)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                }
                .padding(.vertical, 4)
            }

            // Current readings
            if !vm.latestReadings.isEmpty {
                Divider()
                ForEach(Array(vm.latestReadings), id: \.key) { type, value in
                    HStack {
                        sensorIcon(for: type)
                        Text(sensorLabel(for: type))
                            .font(.caption)
                        Spacer()
                        Text(sensorValue(type: type, value: value))
                            .font(.subheadline.bold())
                    }
                }
            }
        }
        .padding(.top, 8)
    }

    private func sensorIcon(for type: SensorType) -> some View {
        switch type {
        case .hr:
            return Image(systemName: "heart.fill").foregroundStyle(.red)
        case .cadence:
            return Image(systemName: "arrow.clockwise").foregroundStyle(.blue)
        case .power:
            return Image(systemName: "bolt.fill").foregroundStyle(.yellow)
        }
    }

    private func sensorLabel(for type: SensorType) -> String {
        switch type {
        case .hr: "Heart Rate"
        case .cadence: "Cadence"
        case .power: "Power"
        }
    }

    private func sensorValue(type: SensorType, value: Double) -> String {
        switch type {
        case .hr: "\(Int(value)) bpm"
        case .cadence: "\(Int(value)) rpm"
        case .power: "\(Int(value)) W"
        }
    }
}
