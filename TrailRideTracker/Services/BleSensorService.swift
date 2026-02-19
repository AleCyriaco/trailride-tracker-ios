import Foundation
import CoreBluetooth
import Combine

final class BleSensorService: NSObject, ObservableObject {

    // MARK: - BLE UUIDs

    private static let hrServiceUUID = CBUUID(string: "180D")
    private static let hrCharUUID = CBUUID(string: "2A37")
    private static let cscServiceUUID = CBUUID(string: "1816")
    private static let cscCharUUID = CBUUID(string: "2A5B")
    private static let powerServiceUUID = CBUUID(string: "1818")
    private static let powerCharUUID = CBUUID(string: "2A63")

    private static let scanServices = [hrServiceUUID, cscServiceUUID, powerServiceUUID]

    // MARK: - Published

    @Published var discoveredPeripherals: [CBPeripheral] = []
    @Published var connectedPeripheralIds: Set<UUID> = []
    @Published var latestReadings: [SensorType: Double] = [:]

    // MARK: - Callbacks

    var onSensorReading: ((SensorType, Double) -> Void)?

    // MARK: - Private

    private var centralManager: CBCentralManager!
    private var connectedPeripherals: [UUID: CBPeripheral] = [:]

    // CSC state for cadence RPM calculation
    private var lastCrankRevs: UInt16 = 0
    private var lastCrankEventTime: UInt16 = 0
    private var hasPreviousCrankData = false

    override init() {
        super.init()
        centralManager = CBCentralManager(delegate: self, queue: nil)
    }

    // MARK: - Public API

    func startScan() {
        guard centralManager.state == .poweredOn else { return }
        discoveredPeripherals = []
        centralManager.scanForPeripherals(
            withServices: Self.scanServices,
            options: [CBCentralManagerScanOptionAllowDuplicatesKey: false]
        )
        // Auto-stop after 8 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in
            self?.centralManager.stopScan()
        }
    }

    func stopScan() {
        centralManager.stopScan()
    }

    func connect(peripheral: CBPeripheral) {
        centralManager.connect(peripheral, options: nil)
    }

    func disconnectAll() {
        for peripheral in connectedPeripherals.values {
            centralManager.cancelPeripheralConnection(peripheral)
        }
        connectedPeripherals.removeAll()
        connectedPeripheralIds.removeAll()
        latestReadings.removeAll()
        hasPreviousCrankData = false
    }
}

// MARK: - CBCentralManagerDelegate

extension BleSensorService: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        // Only scan when powered on
    }

    func centralManager(_ central: CBCentralManager,
                         didDiscover peripheral: CBPeripheral,
                         advertisementData: [String: Any],
                         rssi RSSI: NSNumber) {
        if !discoveredPeripherals.contains(where: { $0.identifier == peripheral.identifier }) {
            discoveredPeripherals.append(peripheral)
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        connectedPeripherals[peripheral.identifier] = peripheral
        connectedPeripheralIds.insert(peripheral.identifier)
        peripheral.delegate = self
        peripheral.discoverServices(Self.scanServices)
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        connectedPeripherals.removeValue(forKey: peripheral.identifier)
        connectedPeripheralIds.remove(peripheral.identifier)
    }
}

// MARK: - CBPeripheralDelegate

extension BleSensorService: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard let services = peripheral.services else { return }
        for service in services {
            let charUUIDs: [CBUUID]
            switch service.uuid {
            case Self.hrServiceUUID: charUUIDs = [Self.hrCharUUID]
            case Self.cscServiceUUID: charUUIDs = [Self.cscCharUUID]
            case Self.powerServiceUUID: charUUIDs = [Self.powerCharUUID]
            default: continue
            }
            peripheral.discoverCharacteristics(charUUIDs, for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        guard let chars = service.characteristics else { return }
        for char in chars {
            if char.properties.contains(.notify) {
                peripheral.setNotifyValue(true, for: char)
            }
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard let data = characteristic.value, !data.isEmpty else { return }

        switch characteristic.uuid {
        case Self.hrCharUUID:
            parseHeartRate(data)
        case Self.cscCharUUID:
            parseCadence(data)
        case Self.powerCharUUID:
            parsePower(data)
        default:
            break
        }
    }

    // MARK: - Parsing

    private func parseHeartRate(_ data: Data) {
        let bytes = [UInt8](data)
        guard bytes.count >= 2 else { return }

        let flags = bytes[0]
        let hr16Bit = (flags & 0x01) != 0
        let value: Double

        if hr16Bit && bytes.count >= 3 {
            value = Double(UInt16(bytes[1]) | (UInt16(bytes[2]) << 8))
        } else {
            value = Double(bytes[1])
        }

        DispatchQueue.main.async { [weak self] in
            self?.latestReadings[.hr] = value
            self?.onSensorReading?(.hr, value)
        }
    }

    private func parseCadence(_ data: Data) {
        let bytes = [UInt8](data)
        guard bytes.count >= 1 else { return }

        let flags = bytes[0]
        let hasCrankData = (flags & 0x02) != 0
        guard hasCrankData else { return }

        var offset = 1
        // Skip wheel data if present
        if (flags & 0x01) != 0 {
            offset += 6
        }

        guard bytes.count >= offset + 4 else { return }

        let crankRevs = UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
        let crankEventTime = UInt16(bytes[offset + 2]) | (UInt16(bytes[offset + 3]) << 8)

        if hasPreviousCrankData {
            let deltaRevs = (crankRevs &- lastCrankRevs)
            let deltaTime = (crankEventTime &- lastCrankEventTime)

            if deltaTime > 0 && deltaRevs > 0 {
                let seconds = Double(deltaTime) / 1024.0
                let rpm = (Double(deltaRevs) / seconds) * 60.0

                if rpm > 0 && rpm < 250 {
                    DispatchQueue.main.async { [weak self] in
                        self?.latestReadings[.cadence] = rpm
                        self?.onSensorReading?(.cadence, rpm)
                    }
                }
            }
        }

        lastCrankRevs = crankRevs
        lastCrankEventTime = crankEventTime
        hasPreviousCrankData = true
    }

    private func parsePower(_ data: Data) {
        let bytes = [UInt8](data)
        guard bytes.count >= 4 else { return }

        // Bytes 2-3: instantaneous power (signed 16-bit LE)
        var raw = Int(UInt16(bytes[2]) | (UInt16(bytes[3]) << 8))
        if raw & 0x8000 != 0 {
            raw -= 0x10000
        }
        let watts = Double(raw)

        DispatchQueue.main.async { [weak self] in
            self?.latestReadings[.power] = watts
            self?.onSensorReading?(.power, watts)
        }
    }
}
