//
//  AppDiskUsage.swift
//  StatsMonitor
//
//  Application disk usage model
//

import Foundation
import AppKit

struct AppDiskUsage: Identifiable {
    let id = UUID()
    let name: String           // Application name
    let path: String           // Full path to app
    let sizeGB: Double         // Size in GB
    let icon: NSImage?         // App icon

    var formattedSize: String {
        if sizeGB >= 1.0 {
            return String(format: "%.2f GB", sizeGB)
        } else {
            return String(format: "%.0f MB", sizeGB * 1024)
        }
    }
}
