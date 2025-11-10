//
//  MemoryChartView.swift
//  StatsMonitor
//
//  Memory usage chart wrapper
//

import SwiftUI

struct MemoryChartView: View {
    let data: HistoricalData
    let currentValue: Double
    let currentFormatted: String

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "memorychip")
                    .foregroundColor(colorForValue(currentValue))
                Text("Memory Usage")
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(currentFormatted)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(colorForValue(currentValue))
                    Text(String(format: "%.1f%%", currentValue))
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
            .padding(.bottom, 12)

            LineChartView(
                data: data.allPoints,
                title: "Last 60 seconds",
                color: colorForValue(currentValue),
                unit: "%"
            )
        }
    }

    private func colorForValue(_ value: Double) -> Color {
        switch value {
        case 0..<60:
            return .green
        case 60..<80:
            return .orange
        default:
            return .red
        }
    }
}
