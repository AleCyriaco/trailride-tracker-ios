import Foundation
import CoreBluetooth
import Combine

@Observable
final class SensorPanelViewModel {
    var discoveredDevices: [CBPeripheral] = []
    var connectedIds: Set<UUID> = []
    var latestReadings: [SensorType: Double] = [:]
    var isScanning = false

    private let deps: AppDependencies
    private var cancellables = Set<AnyCancellable>()

    init(deps: AppDependencies) {
        self.deps = deps
        observe()
    }

    func startScan() {
        isScanning = true
        deps.bleSensorService.startScan()
    }

    func stopScan() {
        isScanning = false
        deps.bleSensorService.stopScan()
    }

    func connect(to peripheral: CBPeripheral) {
        deps.bleSensorService.connect(peripheral: peripheral)
    }

    private func observe() {
        deps.bleSensorService.$discoveredPeripherals
            .receive(on: DispatchQueue.main)
            .sink { [weak self] peripherals in
                self?.discoveredDevices = peripherals
            }
            .store(in: &cancellables)

        deps.bleSensorService.$connectedPeripheralIds
            .receive(on: DispatchQueue.main)
            .sink { [weak self] ids in
                self?.connectedIds = ids
            }
            .store(in: &cancellables)

        deps.bleSensorService.$latestReadings
            .receive(on: DispatchQueue.main)
            .sink { [weak self] readings in
                self?.latestReadings = readings
            }
            .store(in: &cancellables)
    }
}
