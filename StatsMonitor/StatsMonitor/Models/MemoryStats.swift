//
//  MemoryStats.swift
//  StatsMonitor
//

import Foundation

struct MemoryStats: ResourceStats {
    let totalGB: Double
    let usedGB: Double
    let freeGB: Double
    let pressurePercentage: Double

    var usagePercentage: Double {
        guard totalGB > 0 else { return 0 }
        return (usedGB / totalGB) * 100
    }

    var formattedUsage: String {
        String(format: "%.1f/%.1f GB", usedGB, totalGB)
    }

    var formattedPercentage: String {
        String(format: "%.1f%%", usagePercentage)
    }
    // loadLevel is provided by ResourceStats protocol extension
}
