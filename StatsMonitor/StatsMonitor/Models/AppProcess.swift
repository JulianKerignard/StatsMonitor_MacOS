//
//  AppProcess.swift
//  StatsMonitor
//
//  Process information model
//

import Foundation
import AppKit

struct AppProcess: Identifiable {
    let id: Int32              // PID
    let name: String           // Process name
    let cpuPercentage: Double  // CPU usage %
    let memoryMB: Double       // Memory in MB
    let icon: NSImage?         // App icon if available

    var formattedCPU: String {
        String(format: "%.1f%%", cpuPercentage)
    }

    var formattedMemory: String {
        if memoryMB >= 1024 {
            return String(format: "%.1f GB", memoryMB / 1024)
        } else {
            return String(format: "%.0f MB", memoryMB)
        }
    }
}
