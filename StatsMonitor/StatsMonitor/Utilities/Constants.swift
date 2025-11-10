//
//  Constants.swift
//  StatsMonitor
//
//  Global constants for thresholds, limits, and configuration
//  Thread-safe constants accessible from any isolation context
//

import Foundation

// MARK: - Resource Thresholds

nonisolated(unsafe) let kLowThreshold: Double = 60.0
nonisolated(unsafe) let kMediumThreshold: Double = 80.0

// MARK: - Process Monitoring

nonisolated(unsafe) let kMaxPIDsToScan: Int = 2048
nonisolated(unsafe) let kMaxActiveProcesses: Int = 300
nonisolated(unsafe) let kMinCPUThreshold: Double = 0.1
nonisolated(unsafe) let kMinMemoryThreshold: Double = 10.0
nonisolated(unsafe) let kTopProcessesCount: Int = 5
nonisolated(unsafe) let kProcessUpdateInterval: TimeInterval = 5.0

// MARK: - Cache Configuration

nonisolated(unsafe) let kIconCacheExpiry: TimeInterval = 300 // 5 minutes
nonisolated(unsafe) let kMaxIconCacheSize: Int = 150
nonisolated(unsafe) let kMaxProcessSnapshotCache: Int = 200
nonisolated(unsafe) let kProcessCacheExpiry: TimeInterval = 300 // 5 minutes

// MARK: - History Configuration

nonisolated(unsafe) let kMaxDataPoints: Int = 60 // 60 seconds at 1Hz
nonisolated(unsafe) let kCollectionInterval: TimeInterval = 2.0

// MARK: - UI Configuration

nonisolated(unsafe) let kCornerRadiusSmall: CGFloat = 6
nonisolated(unsafe) let kCornerRadiusMedium: CGFloat = 12
nonisolated(unsafe) let kCornerRadiusLarge: CGFloat = 16

nonisolated(unsafe) let kSpacingTiny: CGFloat = 4
nonisolated(unsafe) let kSpacingSmall: CGFloat = 8
nonisolated(unsafe) let kSpacingMedium: CGFloat = 12
nonisolated(unsafe) let kSpacingLarge: CGFloat = 16
nonisolated(unsafe) let kSpacingXLarge: CGFloat = 24

nonisolated(unsafe) let kMiniChartHeight: CGFloat = 60
nonisolated(unsafe) let kDetailedChartHeight: CGFloat = 100

// MARK: - Legacy namespace (for backward compatibility)

enum Constants {
    enum ResourceThresholds {
        static let lowThreshold = kLowThreshold
        static let mediumThreshold = kMediumThreshold
    }

    enum ProcessMonitoring {
        static let maxPIDsToScan = kMaxPIDsToScan
        static let maxActiveProcesses = kMaxActiveProcesses
        static let minCPUThreshold = kMinCPUThreshold
        static let minMemoryThreshold = kMinMemoryThreshold
        static let topProcessesCount = kTopProcessesCount
        static let updateInterval = kProcessUpdateInterval
    }

    enum Cache {
        static let iconCacheExpiry = kIconCacheExpiry
        static let maxIconCacheSize = kMaxIconCacheSize
        static let maxProcessSnapshotCache = kMaxProcessSnapshotCache
        static let processCacheExpiry = kProcessCacheExpiry
    }

    enum History {
        static let maxDataPoints = kMaxDataPoints
        static let collectionInterval = kCollectionInterval
    }

    enum UI {
        static let cornerRadiusSmall = kCornerRadiusSmall
        static let cornerRadiusMedium = kCornerRadiusMedium
        static let cornerRadiusLarge = kCornerRadiusLarge
        static let spacingTiny = kSpacingTiny
        static let spacingSmall = kSpacingSmall
        static let spacingMedium = kSpacingMedium
        static let spacingLarge = kSpacingLarge
        static let spacingXLarge = kSpacingXLarge
        static let miniChartHeight = kMiniChartHeight
        static let detailedChartHeight = kDetailedChartHeight
    }
}
