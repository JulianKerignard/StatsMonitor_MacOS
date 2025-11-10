//
//  AppDiskMonitor.swift
//  StatsMonitor
//
//  Monitor disk usage by applications
//

import Foundation
import AppKit
import os.log

/// Actor for scanning applications and calculating their disk usage
/// Thread-safe disk scanning with caching to avoid expensive FileManager operations
/// Scans /Applications, /System/Applications, and ~/Applications directories
actor AppDiskMonitor {
    private let logger = Logger(subsystem: "com.statsmonitor.app", category: "AppDiskMonitor")
    private var cachedApps: [AppDiskUsage] = []
    private var lastScanDate: Date?
    private let cacheInterval: TimeInterval = 600 // 10 minutes

    func getTopApps(limit: Int = 10) async -> [AppDiskUsage] {
        // Return cached results if recent
        if let lastScan = lastScanDate,
           Date().timeIntervalSince(lastScan) < cacheInterval,
           !cachedApps.isEmpty {
            return Array(cachedApps.prefix(limit))
        }

        // Scan applications
        let apps = await scanApplications()
        cachedApps = apps
        lastScanDate = Date()
        
        return Array(apps.prefix(limit))
    }

    func refreshCache() {
        lastScanDate = nil
    }

    private func scanApplications() async -> [AppDiskUsage] {
        var apps: [AppDiskUsage] = []

        let applicationPaths = [
            "/Applications",
            "/System/Applications",
            NSHomeDirectory() + "/Applications"
        ]

        for basePath in applicationPaths {
            guard let urls = try? FileManager.default.contentsOfDirectory(
                at: URL(fileURLWithPath: basePath),
                includingPropertiesForKeys: nil,
                options: [.skipsHiddenFiles]
            ) else { continue }

            let appURLs = urls.filter { $0.pathExtension == "app" }

            for appURL in appURLs {
                if let app = createAppDiskUsage(from: appURL) {
                    apps.append(app)
                }
            }
        }

        // Sort by size descending
        apps.sort { $0.sizeGB > $1.sizeGB }

        return apps
    }

    private func createAppDiskUsage(from url: URL) -> AppDiskUsage? {
        let name = url.deletingPathExtension().lastPathComponent
        let path = url.path

        // Calculate size
        let sizeBytes = calculateDirectorySize(url: url)
        let sizeGB = Double(sizeBytes) / 1_073_741_824

        // Get icon
        let icon = NSWorkspace.shared.icon(forFile: path)

        return AppDiskUsage(
            name: name,
            path: path,
            sizeGB: sizeGB,
            icon: icon
        )
    }

    private func calculateDirectorySize(url: URL) -> UInt64 {
        var totalSize: UInt64 = 0

        guard let enumerator = FileManager.default.enumerator(
            at: url,
            includingPropertiesForKeys: [.totalFileAllocatedSizeKey, .isRegularFileKey],
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        ) else {
            logger.warning("Failed to create enumerator for \(url.path)")
            return 0
        }

        for case let fileURL as URL in enumerator {
            do {
                let resourceValues = try fileURL.resourceValues(forKeys: [.isRegularFileKey, .totalFileAllocatedSizeKey])
                guard let isRegularFile = resourceValues.isRegularFile,
                      isRegularFile else {
                    continue
                }

                totalSize += UInt64(resourceValues.totalFileAllocatedSize ?? 0)
            } catch {
                // Log but don't fail - some files may be inaccessible due to permissions
                logger.debug("Failed to read file attributes for \(fileURL.path): \(error.localizedDescription)")
                continue
            }
        }

        return totalSize
    }
}
