import UIKit

struct DeviceInfo {

    let model: String
    let modelIdentifier: String
    let systemName: String
    let systemVersion: String
    let identifierForVendor: String

    let screenSize: String
    let screenScale: String

    let locale: String
    let preferredLanguages: String
    let timezone: String

    let physicalMemory: String
    let processorCount: String
    let batteryLevel: String
    let freeDiskSpace: String
    let lowPowerMode: String

    let bundleIdentifier: String
    let appVersion: String
    let appBuild: String

    static var current: DeviceInfo {
        let device = UIDevice.current
        let screen = UIScreen.main
        let bundle = Bundle.main
        let processInfo = ProcessInfo.processInfo

        let version =
            bundle.object(
                forInfoDictionaryKey: "CFBundleShortVersionString"
            ) as? String ?? "-"

        let build =
            bundle.object(
                forInfoDictionaryKey: "CFBundleVersion"
            ) as? String ?? "-"

        let size = screen.bounds.size

        device.isBatteryMonitoringEnabled = true
        let batteryValue = device.batteryLevel
        let batteryText = batteryValue < 0
            ? "Unknown"
            : "\(Int(batteryValue * 100))%"

        let freeDiskBytes: Int64 = {
            let url = URL(fileURLWithPath: NSHomeDirectory())
            let values = try? url.resourceValues(
                forKeys: [.volumeAvailableCapacityForImportantUsageKey]
            )
            return values?.volumeAvailableCapacityForImportantUsage ?? 0
        }()

        return DeviceInfo(
            model: device.model,
            modelIdentifier: modelIdentifier,
            systemName: device.systemName,
            systemVersion: device.systemVersion,
            identifierForVendor: device.identifierForVendor?.uuidString ?? "-",
            screenSize: "\(Int(size.width)) × \(Int(size.height))",
            screenScale: "\(screen.scale)x",
            locale: Locale.current.identifier,
            preferredLanguages: Locale.preferredLanguages.joined(separator: ", "),
            timezone: TimeZone.current.identifier,
            physicalMemory: ByteCountFormatter.string(
                fromByteCount: Int64(processInfo.physicalMemory),
                countStyle: .memory
            ),
            processorCount: "\(processInfo.processorCount) cores",
            batteryLevel: batteryText,
            freeDiskSpace: ByteCountFormatter.string(
                fromByteCount: freeDiskBytes,
                countStyle: .file
            ),
            lowPowerMode: processInfo.isLowPowerModeEnabled ? "On" : "Off",
            bundleIdentifier: bundle.bundleIdentifier ?? "-",
            appVersion: version,
            appBuild: build
        )
    }

    /// Identifier model seperti "iPhone15,2" (UIDevice.model hanya mengembalikan "iPhone").
    private static var modelIdentifier: String {
        var systemInfo = utsname()
        uname(&systemInfo)

        return Mirror(reflecting: systemInfo.machine)
            .children
            .reduce(into: "") { result, element in
                guard let value = element.value as? Int8, value != 0 else { return }
                result += String(UnicodeScalar(UInt8(value)))
            }
    }
}
