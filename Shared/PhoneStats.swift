import Darwin
import Foundation
import UIKit

enum PhoneStats {
    static func modelIdentifier() -> String {
        var sys = utsname()
        uname(&sys)
        return withUnsafePointer(to: &sys.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) {
                String(cString: $0)
            }
        }
    }

    static func specs() -> (model: String, cpu: String, gpu: String) {
        switch modelIdentifier() {
        case "iPhone15,2": return ("iPhone 14 Pro", "A16 Bionic (6c)", "Apple GPU (5c)")
        case "iPhone15,3": return ("iPhone 14 Pro Max", "A16 Bionic (6c)", "Apple GPU (5c)")
        case "iPhone14,7": return ("iPhone 14", "A15 Bionic (6c)", "Apple GPU (5c)")
        case "iPhone14,8": return ("iPhone 14 Plus", "A15 Bionic (6c)", "Apple GPU (5c)")
        case "iPhone15,4": return ("iPhone 15", "A16 Bionic (6c)", "Apple GPU (5c)")
        case "iPhone15,5": return ("iPhone 15 Plus", "A16 Bionic (6c)", "Apple GPU (5c)")
        case "iPhone16,1": return ("iPhone 15 Pro", "A17 Pro (6c)", "Apple GPU (6c)")
        case "iPhone16,2": return ("iPhone 15 Pro Max", "A17 Pro (6c)", "Apple GPU (6c)")
        case "iPhone17,1": return ("iPhone 16 Pro", "A18 Pro (6c)", "Apple GPU (6c)")
        case "iPhone17,2": return ("iPhone 16 Pro Max", "A18 Pro (6c)", "Apple GPU (6c)")
        default:
            let cores = ProcessInfo.processInfo.processorCount
            return (modelIdentifier(), "ARM64 (\(cores)c)", "Apple GPU")
        }
    }

    static func storageUsage() -> String {
        let url = URL(fileURLWithPath: NSHomeDirectory())
        guard let vals = try? url.resourceValues(forKeys: [
            .volumeTotalCapacityKey,
            .volumeAvailableCapacityForImportantUsageKey
        ]),
        let total = vals.volumeTotalCapacity,
        let free = vals.volumeAvailableCapacityForImportantUsage else {
            return "n/a"
        }
        let totalG = Double(total) / 1_000_000_000
        let usedG = Double(total - Int(free)) / 1_000_000_000
        return String(format: "%.0f/%.0fG", usedG, totalG)
    }

    static func screenInfo() -> String {
        let s = UIScreen.main
        let w = Int(s.nativeBounds.width)
        let h = Int(s.nativeBounds.height)
        return "\(w)x\(h)@\(s.maximumFramesPerSecond)Hz"
    }

    static func localIP() -> String {
        var address = "no-ip"
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else { return address }
        defer { freeifaddrs(ifaddr) }

        var cellularFallback: String?
        for ptr in sequence(first: firstAddr, next: { $0.pointee.ifa_next }) {
            let interface = ptr.pointee
            let addrFamily = interface.ifa_addr.pointee.sa_family
            if addrFamily == UInt8(AF_INET) {
                let name = String(cString: interface.ifa_name)
                var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                getnameinfo(
                    interface.ifa_addr,
                    socklen_t(interface.ifa_addr.pointee.sa_len),
                    &hostname,
                    socklen_t(hostname.count),
                    nil,
                    socklen_t(0),
                    NI_NUMERICHOST
                )
                let ip = String(cString: hostname)
                if name == "en0" {
                    return ip
                } else if name == "pdp_ip0" {
                    cellularFallback = ip
                }
            }
        }
        return cellularFallback ?? address
    }

    static func ramUsage() -> String {
        let totalBytes = Double(ProcessInfo.processInfo.physicalMemory)
        let totalGB = totalBytes / (1024 * 1024 * 1024)

        var vmStats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.stride / MemoryLayout<integer_t>.stride)
        let kerr = withUnsafeMutablePointer(to: &vmStats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }
        guard kerr == KERN_SUCCESS else {
            return String(format: "?/%.1fG", totalGB)
        }

        let pageSize = Double(vm_kernel_page_size)
        let usedPages = Double(vmStats.active_count) + Double(vmStats.wire_count) + Double(vmStats.compressor_page_count)
        let usedGB = (usedPages * pageSize) / (1024 * 1024 * 1024)
        return String(format: "%.1f/%.1fG", usedGB, totalGB)
    }

    static func batteryPercent() -> Int {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let level = UIDevice.current.batteryLevel
        return level >= 0 ? Int(level * 100) : 100
    }

    static func uptimeShort() -> String {
        let sec = Int(ProcessInfo.processInfo.systemUptime)
        let d = sec / 86400
        let h = (sec % 86400) / 3600
        let m = (sec % 3600) / 60
        if d > 0 { return "\(d)d\(h)h" }
        if h > 0 { return "\(h)h\(m)m" }
        return "\(m)m"
    }

    static func summaryLine() -> String {
        "ram:\(ramUsage()) \(localIP())"
    }
}
