//
//  DynamicMenuBarIcon.swift
//  StatsMonitor
//
//  Dynamic menu bar icon showing system stats
//

import SwiftUI

struct DynamicMenuBarIcon: View {
    let stats: SystemStats
    let mode: MenuBarDisplayMode

    var body: some View {
        HStack(spacing: 4) {
            // Icon based on mode
            Image(systemName: iconName)
                .foregroundColor(iconColor)
                .font(.system(size: 14))

            // Display text based on mode
            Text(displayText)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundColor(iconColor)
        }
        .padding(.horizontal, 4)
    }

    private var iconName: String {
        switch mode {
        case .cpu: return "cpu"
        case .memory: return "memorychip"
        case .network: return "network"
        }
    }

    private var displayText: String {
        switch mode {
        case .cpu:
            return String(format: "%.0f%%", stats.cpu.usagePercentage)
        case .memory:
            return String(format: "%.0f%%", stats.memory.usagePercentage)
        case .network:
            let uploadMBps = stats.network.uploadMBps
            let downloadMBps = stats.network.downloadMBps

            if uploadMBps >= 0.1 || downloadMBps >= 0.1 {
                // Show MB/s
                return String(format: "↑%.1f ↓%.1f", uploadMBps, downloadMBps)
            } else {
                // Show KB/s
                let uploadKBps = stats.network.uploadBytesPerSecond / 1_024
                let downloadKBps = stats.network.downloadBytesPerSecond / 1_024
                return String(format: "↑%.0f ↓%.0f", uploadKBps, downloadKBps)
            }
        }
    }

    private var percentage: Double {
        switch mode {
        case .cpu: return stats.cpu.usagePercentage
        case .memory: return stats.memory.usagePercentage
        case .network: return 0 // Network doesn't have a percentage
        }
    }

    private var iconColor: Color {
        // For network mode, use primary color
        if mode == .network {
            return .primary
        }

        // For CPU and memory, use color based on percentage
        switch percentage {
        case 0..<60:
            return .primary
        case 60..<80:
            return .orange
        default:
            return .red
        }
    }
}
