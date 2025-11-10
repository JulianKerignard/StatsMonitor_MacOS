//
//  CPUChartView.swift
//  StatsMonitor
//
//  CPU usage chart wrapper
//

import SwiftUI

struct CPUChartView: View {
    let data: HistoricalData
    let currentValue: Double
    let cores: [CPUCoreStats]
    let coreCount: Int

    @State private var showCores = false

    var body: some View {
        VStack(spacing: 0) {
            // Header modernisé
            HStack {
                HStack(spacing: 12) {
                    Image(systemName: "cpu")
                        .font(.system(size: 24))
                        .foregroundColor(Color.forUsagePercentage(currentValue))
                    
                    Text("CPU Usage")
                        .font(.system(size: 18, weight: .bold))
                }
                
                Spacer()

                // Toggle pour cores - style moderne
                if coreCount > 0 {
                    Button(action: {
                        withAnimation(.smooth(duration: 0.3)) {
                            showCores.toggle()
                        }
                    }) {
                        HStack(spacing: 6) {
                            Text("\(coreCount) cores")
                                .font(.system(size: 12, weight: .medium))
                            Image(systemName: showCores ? "chevron.up.circle.fill" : "chevron.down.circle.fill")
                                .font(.system(size: 14))
                        }
                        .foregroundColor(.blue)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                }

                Text(String(format: "%.1f%%", currentValue))
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Color.forUsagePercentage(currentValue))
                    .monospacedDigit()
            }
            .padding(.bottom, 16)

            LineChartView(
                data: data.allPoints,
                title: "Last 60 seconds",
                color: Color.forUsagePercentage(currentValue),
                unit: "%"
            )

            // Individual cores section avec animation
            if showCores && !cores.isEmpty {
                CPUCoresView(cores: cores)
                    .padding(.top, 20)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .top)),
                        removal: .opacity
                    ))
            }
        }
    }
}
