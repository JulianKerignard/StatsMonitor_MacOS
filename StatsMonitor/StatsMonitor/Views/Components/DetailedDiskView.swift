//
//  DetailedDiskView.swift
//  StatsMonitor
//
//  Detailed disk view with top applications
//

import SwiftUI

struct DetailedDiskView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor
    @StateObject private var diskService = AppDiskMonitorService.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: "internaldrive.fill")
                    .font(.system(size: 20))
                    .foregroundColor(colorForDisk())

                VStack(alignment: .leading, spacing: 2) {
                    Text("Disk")
                        .font(.system(size: 16, weight: .bold))

                    Text("\(systemMonitor.stats.disk.formattedUsage)")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }

                Spacer()

                Text(systemMonitor.stats.disk.formattedPercentage)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(colorForDisk())
            }

            Divider()

            // Progress bar
            ProgressBarView(
                percentage: systemMonitor.stats.disk.usagePercentage,
                color: colorForDisk()
            )

            Divider()

            // Mini chart showing Disk history
            VStack(alignment: .leading, spacing: 4) {
                Text("History (Last 60s)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.secondary)

                MiniChartView(
                    data: systemMonitor.diskHistory.allPoints,
                    color: colorForDisk(),
                    maxValue: 100
                )
            }

            Divider()

            // Top apps section
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Largest Applications")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.secondary)

                    Spacer()

                    if diskService.isLoading && !diskService.topApps.isEmpty {
                        // Only show small indicator when refreshing existing data
                        HStack(spacing: 4) {
                            ProgressView()
                                .scaleEffect(0.6)
                                .frame(width: 12, height: 12)
                            Text("Updating...")
                                .font(.system(size: 9))
                                .foregroundColor(.secondary)
                        }
                    } else if !diskService.isLoading {
                        Button(action: refreshApps) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 10))
                                .foregroundColor(.blue)
                        }
                        .buttonStyle(.plain)
                    }
                }

                if diskService.isLoading && diskService.topApps.isEmpty {
                    LoadingStateView(message: "Scanning applications...")
                } else if diskService.topApps.isEmpty {
                    EmptyStateView(
                        title: "No applications found",
                        subtitle: "Click refresh to scan"
                    )
                } else {
                    // Show apps list
                    ForEach(diskService.topApps.prefix(8)) { app in
                        appRow(app)
                    }
                }
            }
        }
        .padding(.horizontal, 14)
        .frame(maxHeight: .infinity, alignment: .top)
        .onAppear {
            // Scan automatically on launch if not already scanned
            if diskService.topApps.isEmpty && !diskService.isLoading {
                diskService.loadTopApps()
            }
        }
    }

    private func appRow(_ app: AppDiskUsage) -> some View {
        HStack(spacing: 8) {
            // Icon
            AppIconView(icon: app.icon, size: 20, cornerRadius: 4)

            // Name
            Text(app.name)
                .font(.system(size: 11))
                .lineLimit(1)

            Spacer(minLength: 4)

            // Size
            Text(app.formattedSize)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
                .frame(minWidth: 60, alignment: .trailing)
        }
        .padding(.vertical, 2)
    }

    private func refreshApps() {
        Task {
            await diskService.refreshCache()
            diskService.loadTopApps()
        }
    }

    private func colorForDisk() -> Color {
        Color.forUsagePercentage(systemMonitor.stats.disk.usagePercentage)
    }
}

