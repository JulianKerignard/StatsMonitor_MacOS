//
//  DetailedMemoryStats.swift
//  StatsMonitor
//
//  Detailed memory statistics with breakdown
//

import Foundation

enum MemoryPressureLevel: String {
    case normal = "Normal"
    case warning = "Warning"
    case critical = "Critical"

    var color: String {
        switch self {
        case .normal: return "green"
        case .warning: return "orange"
        case .critical: return "red"
        }
    }
}

struct DetailedMemoryStats {
    let totalGB: Double
    let activeGB: Double       // Active memory (apps in use)
    let wiredGB: Double        // System/kernel memory
    let compressedGB: Double   // Compressed memory
    let cachedGB: Double       // Inactive/cached memory
    let freeGB: Double         // Free memory

    let swapUsedGB: Double
    let swapTotalGB: Double

    let pressureLevel: MemoryPressureLevel

    var usagePercentage: Double {
        guard totalGB > 0 else { return 0 }
        return ((activeGB + wiredGB + compressedGB) / totalGB) * 100
    }

    var formattedTotal: String {
        String(format: "%.1f GB", totalGB)
    }

    var formattedUsed: String {
        let used = activeGB + wiredGB + compressedGB
        return String(format: "%.1f GB", used)
    }

    var formattedSwap: String {
        if swapTotalGB > 0 {
            return String(format: "%.1f/%.1f GB", swapUsedGB, swapTotalGB)
        } else {
            return "Not used"
        }
    }
}
