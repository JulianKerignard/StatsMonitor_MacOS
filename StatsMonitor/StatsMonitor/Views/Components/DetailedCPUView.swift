//
//  DetailedCPUView.swift
//  StatsMonitor
//
//  Detailed CPU view with top processes
//

import SwiftUI

struct DetailedCPUView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor
    @StateObject private var processService = ProcessMonitorService.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: "cpu.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Color.forUsagePercentage(systemMonitor.stats.cpu.usagePercentage))

                VStack(alignment: .leading, spacing: 2) {
                    Text("CPU")
                        .font(.system(size: 16, weight: .bold))

                    Text("\(systemMonitor.stats.cpu.formattedUsage) • \(systemMonitor.stats.cpu.coreCount) cores")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }

                Spacer()

                Text(systemMonitor.stats.cpu.formattedUsage)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color.forUsagePercentage(systemMonitor.stats.cpu.usagePercentage))
            }

            Divider()

            // Progress bar
            ProgressBarView(
                percentage: systemMonitor.stats.cpu.usagePercentage,
                color: Color.forUsagePercentage(systemMonitor.stats.cpu.usagePercentage)
            )

            Divider()

            // Mini chart showing CPU history
            VStack(alignment: .leading, spacing: 4) {
                Text("History (Last 60s)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.secondary)

                MiniChartView(
                    data: systemMonitor.cpuHistory.allPoints,
                    color: Color.forUsagePercentage(systemMonitor.stats.cpu.usagePercentage),
                    maxValue: 100
                )
            }

            Divider()

            // Top processes
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Top Processes")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.secondary)

                    Spacer()

                    if processService.isLoading && !processService.topProcesses.isEmpty {
                        HStack(spacing: 4) {
                            ProgressView()
                                .scaleEffect(0.6)
                                .frame(width: 12, height: 12)
                            Text("Updating...")
                                .font(.system(size: 9))
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                // Column headers
                HStack(spacing: 8) {
                    Text("App")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.8))
                    
                    Spacer()
                    
                    Text("CPU")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.8))
                        .frame(minWidth: 50, alignment: .trailing)
                    
                    Text("Memory")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.8))
                        .frame(minWidth: 50, alignment: .trailing)
                }
                .padding(.horizontal, 28)

                if processService.isLoading && processService.topProcesses.isEmpty {
                    LoadingStateView(message: "Loading processes...")
                } else if processService.topProcesses.isEmpty {
                    EmptyStateView(title: "No processes found")
                } else {
                    ForEach(processService.topProcesses.prefix(5)) { process in
                        processRow(process)
                    }
                }
            }
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 14)
        .onAppear {
            // Start monitoring when view appears
            processService.startMonitoring()
        }
        .onDisappear {
            // Stop monitoring when view disappears to save resources
            processService.stopMonitoring()
        }
    }

    private func processRow(_ process: AppProcess) -> some View {
        HStack(spacing: 8) {
            // Icon
            AppIconView(icon: process.icon, size: 20, cornerRadius: 4)

            // Name
            Text(process.name)
                .font(.system(size: 11))
                .lineLimit(1)

            Spacer(minLength: 4)

            // CPU percentage
            Text(String(format: "%.1f%%", process.cpuPercentage))
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Color.forUsagePercentage(process.cpuPercentage))
                .frame(minWidth: 50, alignment: .trailing)
                .monospacedDigit()
            
            // Memory
            Text(process.formattedMemory)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
                .frame(minWidth: 50, alignment: .trailing)
        }
        .padding(.vertical, 2)
    }
}
