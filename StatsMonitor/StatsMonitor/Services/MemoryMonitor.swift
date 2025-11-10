//
//  MemoryMonitor.swift
//  StatsMonitor
//

import Foundation
import os.log

class MemoryMonitor {
    // Logger for memory monitoring errors and diagnostics
    private let logger = Logger(subsystem: "com.statsmonitor.app", category: "MemoryMonitor")
    func getDetailedMemoryUsage() -> DetailedMemoryStats {
        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)

        let result = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }

        guard result == KERN_SUCCESS else {
            logger.error("Failed to retrieve detailed memory stats: host_statistics64 returned \(result)")
            return DetailedMemoryStats(
                totalGB: 0, activeGB: 0, wiredGB: 0, compressedGB: 0,
                cachedGB: 0, freeGB: 0, swapUsedGB: 0, swapTotalGB: 0,
                pressureLevel: .normal
            )
        }

        let pageSize = Double(vm_kernel_page_size)
        let totalMemory = Double(ProcessInfo.processInfo.physicalMemory)

        // Calculate memory breakdown
        let freePages = Double(stats.free_count)
        let activePages = Double(stats.active_count)
        let inactivePages = Double(stats.inactive_count)
        let wiredPages = Double(stats.wire_count)
        let compressedPages = Double(stats.compressor_page_count)

        // Convert to GB
        let totalGB = totalMemory / ByteSize.GB
        let activeGB = (activePages * pageSize) / ByteSize.GB
        let wiredGB = (wiredPages * pageSize) / ByteSize.GB
        let compressedGB = (compressedPages * pageSize) / ByteSize.GB
        let cachedGB = (inactivePages * pageSize) / ByteSize.GB
        let freeGB = (freePages * pageSize) / ByteSize.GB

        // Get swap info
        let (swapUsedGB, swapTotalGB) = getSwapInfo()

        // Get memory pressure level
        let pressureLevel = getMemoryPressure()

        return DetailedMemoryStats(
            totalGB: totalGB,
            activeGB: activeGB,
            wiredGB: wiredGB,
            compressedGB: compressedGB,
            cachedGB: cachedGB,
            freeGB: freeGB,
            swapUsedGB: swapUsedGB,
            swapTotalGB: swapTotalGB,
            pressureLevel: pressureLevel
        )
    }

    func getMemoryUsage() -> MemoryStats {
        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)

        let result = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }

        guard result == KERN_SUCCESS else {
            logger.error("Failed to retrieve memory stats: host_statistics64 returned \(result)")
            return MemoryStats(totalGB: 0, usedGB: 0, freeGB: 0, pressurePercentage: 0)
        }

        let pageSize = Double(vm_kernel_page_size)
        let totalMemory = Double(ProcessInfo.processInfo.physicalMemory)

        let freePages = Double(stats.free_count)
        let activePages = Double(stats.active_count)
        let wiredPages = Double(stats.wire_count)
        let compressedPages = Double(stats.compressor_page_count)

        // Calculate used memory (App Memory + Wired + Compressed) 
        // This matches Activity Monitor calculation
        let usedMemory = (activePages + wiredPages + compressedPages) * pageSize
        let freeMemory = freePages * pageSize

        let totalGB = totalMemory / ByteSize.GB
        let usedGB = usedMemory / ByteSize.GB
        let freeGB = freeMemory / ByteSize.GB

        let pressure = (usedGB / totalGB) * 100

        return MemoryStats(
            totalGB: totalGB,
            usedGB: usedGB,
            freeGB: freeGB,
            pressurePercentage: pressure
        )
    }

    private func getMemoryPressure() -> MemoryPressureLevel {
        var pressureLevel: Int32 = 0
        var size = MemoryLayout<Int32>.size

        let result = sysctlbyname("kern.memorystatus_vm_pressure_level", &pressureLevel, &size, nil, 0)

        guard result == 0 else {
            let errno = Darwin.errno
            logger.error("Failed to retrieve memory pressure: sysctlbyname returned \(result), errno: \(errno)")
            return .normal
        }

        switch pressureLevel {
        case 1:
            return .normal
        case 2:
            return .warning
        case 4:
            return .critical
        default:
            logger.debug("Unexpected memory pressure level: \(pressureLevel), defaulting to normal")
            return .normal
        }
    }

    private func getSwapInfo() -> (usedGB: Double, totalGB: Double) {
        var swapUsage = xsw_usage()
        var size = MemoryLayout<xsw_usage>.size

        let result = sysctlbyname("vm.swapusage", &swapUsage, &size, nil, 0)

        guard result == 0 else {
            let errno = Darwin.errno
            logger.error("Failed to retrieve swap usage: sysctlbyname returned \(result), errno: \(errno)")
            return (0.0, 0.0)
        }

        // Validate swap data is reasonable
        guard swapUsage.xsu_total >= swapUsage.xsu_used else {
            logger.warning("Invalid swap data: total (\(swapUsage.xsu_total)) < used (\(swapUsage.xsu_used))")
            return (0.0, 0.0)
        }

        let totalGB = Double(swapUsage.xsu_total) / ByteSize.GB
        let usedGB = Double(swapUsage.xsu_used) / ByteSize.GB

        return (usedGB, totalGB)
    }
}
