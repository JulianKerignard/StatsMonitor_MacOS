//
//  CPUMonitor.swift
//  StatsMonitor
//

import Foundation

class CPUMonitor {
    // Cache for delta calculation
    private var previousTotalUser: UInt32 = 0
    private var previousTotalSystem: UInt32 = 0
    private var previousTotalIdle: UInt32 = 0
    private var previousTotalNice: UInt32 = 0
    private var previousPerCore: [(user: UInt32, system: UInt32, idle: UInt32, nice: UInt32)] = []
    
    func getCPUUsage() -> CPUStats {
        var numCPUs: natural_t = 0
        var cpuInfo: processor_info_array_t?
        var numCPUInfo: mach_msg_type_number_t = 0

        let result = host_processor_info(
            mach_host_self(),
            PROCESSOR_CPU_LOAD_INFO,
            &numCPUs,
            &cpuInfo,
            &numCPUInfo
        )

        guard result == KERN_SUCCESS, let cpuInfo = cpuInfo else {
            return CPUStats(usagePercentage: 0, systemPercentage: 0, userPercentage: 0, idlePercentage: 0, coreCount: 0, perCoreStats: [])
        }

        var totalUser: UInt32 = 0
        var totalSystem: UInt32 = 0
        var totalIdle: UInt32 = 0
        var totalNice: UInt32 = 0
        var perCoreStats: [CPUCoreStats] = []

        // Single loop to calculate both totals and per-core stats (optimization)
        for i in 0..<Int(numCPUs) {
            let cpuLoadInfo = cpuInfo.advanced(by: Int(CPU_STATE_MAX) * i)
                .withMemoryRebound(to: integer_t.self, capacity: Int(CPU_STATE_MAX)) { $0 }

            let coreUser = UInt32(cpuLoadInfo[Int(CPU_STATE_USER)])
            let coreSystem = UInt32(cpuLoadInfo[Int(CPU_STATE_SYSTEM)])
            let coreIdle = UInt32(cpuLoadInfo[Int(CPU_STATE_IDLE)])
            let coreNice = UInt32(cpuLoadInfo[Int(CPU_STATE_NICE)])

            // Accumulate totals
            totalUser += coreUser
            totalSystem += coreSystem
            totalIdle += coreIdle
            totalNice += coreNice

            // Calculate per-core percentages using delta from previous measurement
            let coreTotal = coreUser + coreSystem + coreIdle + coreNice
            if coreTotal > 0 {
                // For per-core, we use instantaneous values (acceptable approximation)
                let coreUserPct = Double(coreUser) / Double(coreTotal) * 100
                let coreSystemPct = Double(coreSystem) / Double(coreTotal) * 100
                let coreIdlePct = Double(coreIdle) / Double(coreTotal) * 100
                let coreUsagePct = coreUserPct + coreSystemPct

                perCoreStats.append(CPUCoreStats(
                    id: i,
                    usagePercentage: coreUsagePct,
                    systemPercentage: coreSystemPct,
                    userPercentage: coreUserPct,
                    idlePercentage: coreIdlePct
                ))
            }

            // Store current values for per-core delta (future improvement)
            if i >= previousPerCore.count {
                previousPerCore.append((coreUser, coreSystem, coreIdle, coreNice))
            } else {
                previousPerCore[i] = (coreUser, coreSystem, coreIdle, coreNice)
            }
        }

        // Calculate deltas from previous measurement
        let deltaUser = totalUser - previousTotalUser
        let deltaSystem = totalSystem - previousTotalSystem
        let deltaIdle = totalIdle - previousTotalIdle
        let deltaNice = totalNice - previousTotalNice
        let deltaTotal = deltaUser + deltaSystem + deltaIdle + deltaNice
        
        // Update cache for next call
        previousTotalUser = totalUser
        previousTotalSystem = totalSystem
        previousTotalIdle = totalIdle
        previousTotalNice = totalNice

        // Calculate percentages from delta (not cumulative)
        let userPercentage: Double
        let systemPercentage: Double
        let idlePercentage: Double
        let usagePercentage: Double
        
        if deltaTotal > 0 {
            userPercentage = Double(deltaUser) / Double(deltaTotal) * 100
            systemPercentage = Double(deltaSystem) / Double(deltaTotal) * 100
            idlePercentage = Double(deltaIdle) / Double(deltaTotal) * 100
            usagePercentage = userPercentage + systemPercentage
        } else {
            // First call or no change
            userPercentage = 0
            systemPercentage = 0
            idlePercentage = 100
            usagePercentage = 0
        }

        // Clean up memory
        let cpuInfoSize = MemoryLayout<integer_t>.stride * Int(numCPUInfo)
        vm_deallocate(mach_task_self_, vm_address_t(bitPattern: cpuInfo), vm_size_t(cpuInfoSize))

        return CPUStats(
            usagePercentage: usagePercentage,
            systemPercentage: systemPercentage,
            userPercentage: userPercentage,
            idlePercentage: idlePercentage,
            coreCount: Int(numCPUs),
            perCoreStats: perCoreStats
        )
    }
}
