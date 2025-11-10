//
//  DetailedMemoryView.swift
//  StatsMonitor
//
//  Detailed memory view for menu bar
//

import SwiftUI

struct DetailedMemoryView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: "memorychip.fill")
                    .font(.system(size: 20))
                    .foregroundColor(colorForPressure())

                VStack(alignment: .leading, spacing: 2) {
                    Text("Memory")
                        .font(.system(size: 16, weight: .bold))

                    // Use systemMonitor for consistency
                    Text(systemMonitor.stats.memory.formattedUsage)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }

                Spacer()

                // Pressure badge
                pressureBadge(systemMonitor.detailedMemory.pressureLevel)
            }

            Divider()

            // Memory breakdown
            memoryBreakdown(systemMonitor.detailedMemory)

            Divider()

            // Mini chart showing Memory history
            VStack(alignment: .leading, spacing: 4) {
                Text("History (Last 60s)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.secondary)

                MiniChartView(
                    data: systemMonitor.memoryHistory.allPoints,
                    color: colorForPressure(),
                    maxValue: 100
                )
            }

            Divider()

            // Swap info
            if systemMonitor.detailedMemory.swapTotalGB > 0 {
                HStack {
                    Text("Swap:")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(systemMonitor.detailedMemory.formattedSwap)
                        .font(.system(size: 11, weight: .semibold))
                }
            }

            // Progress bar
            ProgressBarView(
                percentage: systemMonitor.detailedMemory.usagePercentage,
                color: colorForPressure()
            )
        }
        .padding(.horizontal, 14)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private func memoryBreakdown(_ stats: DetailedMemoryStats) -> some View {
        VStack(spacing: 6) {
            memoryRow(
                label: "App Memory",
                value: stats.activeGB,
                color: .blue
            )

            memoryRow(
                label: "Wired",
                value: stats.wiredGB,
                color: .orange
            )

            memoryRow(
                label: "Compressed",
                value: stats.compressedGB,
                color: .purple
            )

            memoryRow(
                label: "Cached",
                value: stats.cachedGB,
                color: .green
            )

            memoryRow(
                label: "Free",
                value: stats.freeGB,
                color: .gray
            )
        }
    }

    private func memoryRow(label: String, value: Double, color: Color) -> some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)

            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.secondary)

            Spacer()

            Text(String(format: "%.1f GB", value))
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.primary)
        }
    }

    private func pressureBadge(_ level: MemoryPressureLevel) -> some View {
        Text(level.rawValue)
            .font(.system(size: 10, weight: .bold))
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(colorForPressureLevel(level))
            .cornerRadius(6)
    }

    private func colorForPressure() -> Color {
        return colorForPressureLevel(systemMonitor.detailedMemory.pressureLevel)
    }

    private func colorForPressureLevel(_ level: MemoryPressureLevel) -> Color {
        switch level {
        case .normal:
            return .green
        case .warning:
            return .orange
        case .critical:
            return .red
        }
    }
}
