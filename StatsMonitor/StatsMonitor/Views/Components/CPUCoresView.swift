//
//  CPUCoresView.swift
//  StatsMonitor
//
//  Individual CPU cores display
//

import SwiftUI
import Charts

struct CPUCoresView: View {
    let cores: [CPUCoreStats]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Individual Cores")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.secondary)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(cores) { core in
                    coreCard(core)
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }

    private func coreCard(_ core: CPUCoreStats) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text("Core \(core.id)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                Spacer()
                Text(String(format: "%.0f%%", core.usagePercentage))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(colorForPercentage(core.usagePercentage))
            }

            // Mini progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 3)
                        .fill(colorForPercentage(core.usagePercentage))
                        .frame(
                            width: geometry.size.width * CGFloat(min(core.usagePercentage, 100) / 100),
                            height: 6
                        )
                        .animation(.easeInOut(duration: 0.2), value: core.usagePercentage)
                }
            }
            .frame(height: 6)
        }
        .padding(8)
        .background(Color.white.opacity(0.05))
        .cornerRadius(8)
    }

    private func colorForPercentage(_ percentage: Double) -> Color {
        switch percentage {
        case 0..<60:
            return .green
        case 60..<80:
            return .orange
        default:
            return .red
        }
    }
}
