//
//  ProcessMonitor.swift
//  StatsMonitor
//
//  Monitor running processes using proc_pidinfo
//

import Foundation
import AppKit
import Darwin
import os.log

/// Actor for monitoring running processes and collecting their statistics
/// Thread-safe access to process information via proc_pidinfo syscalls
/// Maintains caches for CPU calculations and app icons
actor ProcessMonitor {
    // Logger for process monitoring errors and diagnostics
    private let logger = Logger(subsystem: "com.statsmonitor.app", category: "ProcessMonitor")
    enum SortBy {
        case cpu
        case memory
    }

    // Cache for CPU calculation
    private struct ProcessSnapshot {
        let totalTime: UInt64
        let timestamp: Date
    }

    private var processCache: [pid_t: ProcessSnapshot] = [:]

    // Icon cache to avoid reloading icons on every scan
    private var iconCache: [String: NSImage] = [:]
    private var iconCacheTimestamps: [String: Date] = [:]
    private let iconCacheExpiry: TimeInterval = kIconCacheExpiry

    func getTopProcesses(sortBy: SortBy = .cpu, limit: Int = 5) async -> [AppProcess] {
        var processes: [AppProcess] = []

        // Get all PIDs
        let pids = getAllPIDs()

        guard !pids.isEmpty else {
            return []
        }

        // Strategy: Scan all PIDs but filter intelligently
        // Only keep processes that are actually doing something (CPU > threshold or Memory > threshold)
        for pid in pids {
            if let processInfo = getProcessInfo(pid: pid) {
                // Filter out completely idle processes to reduce noise
                if processInfo.cpuPercentage > kMinCPUThreshold
                    || processInfo.memoryMB > kMinMemoryThreshold {
                    processes.append(processInfo)
                }
            }

            // Stop collecting once we have max active processes
            // This is plenty to find the real top consumers
            if processes.count >= kMaxActiveProcesses {
                break
            }
        }

        // Sort and limit
        switch sortBy {
        case .cpu:
            processes.sort { $0.cpuPercentage > $1.cpuPercentage }
        case .memory:
            processes.sort { $0.memoryMB > $1.memoryMB }
        }

        return Array(processes.prefix(limit))
    }

    private func getAllPIDs() -> [pid_t] {
        var pids = [pid_t](repeating: 0, count: kMaxPIDsToScan)

        let result = proc_listallpids(&pids, Int32(pids.count * MemoryLayout<pid_t>.size))

        if result > 0 {
            return Array(pids.prefix(Int(result)))
        } else {
            let errno = Darwin.errno
            logger.error("Failed to list PIDs: proc_listallpids returned \(result), errno: \(errno)")
            return []
        }
    }

    private func getProcessInfo(pid: pid_t) -> AppProcess? {
        // Get process name
        guard let name = getProcessName(pid: pid) else {
            return nil
        }

        // Get task info for memory
        var taskInfo = proc_taskinfo()
        let taskInfoSize = MemoryLayout<proc_taskinfo>.size

        let result = proc_pidinfo(
            pid,
            PROC_PIDTASKINFO,
            0,
            &taskInfo,
            Int32(taskInfoSize)
        )

        guard result == taskInfoSize else {
            // Only log if it's an unexpected error (not a race condition where process died)
            if result != 0 {
                logger.debug("Failed to get task info for PID \(pid) (\(name)): expected \(taskInfoSize) bytes, got \(result)")
            }
            return nil
        }

        // Calculate memory in MB
        let memoryBytes = taskInfo.pti_resident_size
        let memoryMB = Double(memoryBytes) / 1_048_576

        // CPU percentage - proper delta calculation
        let totalTime = taskInfo.pti_total_system + taskInfo.pti_total_user
        let currentTime = Date()
        
        var cpuPercentage: Double = 0.0
        
        if let previousSnapshot = processCache[pid] {
            let timeDelta = currentTime.timeIntervalSince(previousSnapshot.timestamp)
            if timeDelta > 0 {
                let cpuTimeDelta = Double(totalTime - previousSnapshot.totalTime)
                // Convert nanoseconds to seconds and calculate percentage
                cpuPercentage = (cpuTimeDelta / 1_000_000_000.0) / timeDelta * 100.0
            }
        }
        
        // Update cache with current values
        processCache[pid] = ProcessSnapshot(totalTime: totalTime, timestamp: currentTime)

        // Get app icon using PID and name
        let icon = getAppIcon(for: pid, appName: name)

        return AppProcess(
            id: pid,
            name: name,
            cpuPercentage: min(cpuPercentage, 100), // Cap at 100%
            memoryMB: memoryMB,
            icon: icon
        )
    }

    private func getProcessName(pid: pid_t) -> String? {
        let maxSize = 4096
        var buffer = [CChar](repeating: 0, count: maxSize)

        let result = proc_pidpath(pid, &buffer, UInt32(maxSize))

        guard result > 0 else {
            // Don't log - this is very common for system processes that just died
            return nil
        }

        let path = String(cString: buffer)

        // Validate path is not empty
        guard !path.isEmpty else {
            logger.debug("Empty path returned for PID \(pid)")
            return nil
        }

        let name = (path as NSString).lastPathComponent

        // Remove .app extension if present
        if name.hasSuffix(".app") {
            return String(name.dropLast(4))
        }

        return name
    }

    private func getAppIcon(for pid: pid_t, appName: String) -> NSImage? {
        // Check cache first
        if let cachedIcon = iconCache[appName],
           let timestamp = iconCacheTimestamps[appName],
           Date().timeIntervalSince(timestamp) < iconCacheExpiry {
            return cachedIcon
        }

        // Clean icon cache if it's too large
        if iconCache.count >= kMaxIconCacheSize {
            cleanExpiredIconCache()
        }

        // Clean process cache if it's too large (prevent memory leak)
        if processCache.count >= kMaxProcessSnapshotCache {
            cleanStaleProcessCache()
        }

        // First try: Use NSRunningApplication to get the icon directly by PID
        // This is the most reliable method for running apps
        if let runningApp = NSRunningApplication(processIdentifier: pid),
           let icon = runningApp.icon {
            // Cache the icon
            iconCache[appName] = icon
            iconCacheTimestamps[appName] = Date()
            return icon
        }

        // Fallback: Try to find the app in common locations
        let possiblePaths = [
            "/Applications/\(appName).app",
            "/System/Applications/\(appName).app",
            NSHomeDirectory() + "/Applications/\(appName).app"
        ]

        for path in possiblePaths {
            if FileManager.default.fileExists(atPath: path) {
                let icon = NSWorkspace.shared.icon(forFile: path)
                // Cache the icon
                iconCache[appName] = icon
                iconCacheTimestamps[appName] = Date()
                return icon
            }
        }

        return nil
    }

    private func cleanExpiredIconCache() {
        let now = Date()
        let expiredKeys = iconCacheTimestamps.compactMap { key, timestamp in
            now.timeIntervalSince(timestamp) >= iconCacheExpiry ? key : nil
        }

        for key in expiredKeys {
            iconCache.removeValue(forKey: key)
            iconCacheTimestamps.removeValue(forKey: key)
        }
    }

    private func cleanStaleProcessCache() {
        let now = Date()
        let staleKeys = processCache.compactMap { pid, snapshot in
            now.timeIntervalSince(snapshot.timestamp) >= kProcessCacheExpiry ? pid : nil
        }

        for key in staleKeys {
            processCache.removeValue(forKey: key)
        }
    }
}
