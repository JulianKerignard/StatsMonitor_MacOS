//
//  SystemStats.swift
//  StatsMonitor
//

import Foundation

struct SystemStats {
    let cpu: CPUStats
    let memory: MemoryStats
    let disk: DiskStats
    let network: NetworkStats
    let timestamp: Date

    init(cpu: CPUStats, memory: MemoryStats, disk: DiskStats, network: NetworkStats) {
        self.cpu = cpu
        self.memory = memory
        self.disk = disk
        self.network = network
        self.timestamp = Date()
    }

    static var placeholder: SystemStats {
        SystemStats(
            cpu: CPUStats(usagePercentage: 0, systemPercentage: 0, userPercentage: 0, idlePercentage: 100, coreCount: 0, perCoreStats: []),
            memory: MemoryStats(totalGB: 0, usedGB: 0, freeGB: 0, pressurePercentage: 0),
            disk: DiskStats(totalGB: 0, usedGB: 0, freeGB: 0, volumeName: ""),
            network: NetworkStats.zero
        )
    }
}
