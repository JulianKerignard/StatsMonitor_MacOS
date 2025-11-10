//
//  CPUStats.swift
//  StatsMonitor
//

import Foundation

struct CPUCoreStats: Identifiable, ResourceStats {
    let id: Int
    let usagePercentage: Double
    let systemPercentage: Double
    let userPercentage: Double
    let idlePercentage: Double
    // loadLevel is provided by ResourceStats protocol extension
}

struct CPUStats: ResourceStats {
    let usagePercentage: Double
    let systemPercentage: Double
    let userPercentage: Double
    let idlePercentage: Double
    let coreCount: Int
    let perCoreStats: [CPUCoreStats]

    var formattedUsage: String {
        String(format: "%.1f%%", usagePercentage)
    }
    // loadLevel is provided by ResourceStats protocol extension
}
