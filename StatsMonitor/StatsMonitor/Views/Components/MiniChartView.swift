//
//  MiniChartView.swift
//  StatsMonitor
//
//  Mini chart component for displaying historical data
//

import SwiftUI
import Charts

struct MiniChartView: View {
    let data: [HistoricalDataPoint]
    let color: Color
    let showYAxis: Bool
    let maxValue: Double?

    init(data: [HistoricalDataPoint], color: Color, showYAxis: Bool = false, maxValue: Double? = nil) {
        self.data = data
        self.color = color
        self.showYAxis = showYAxis
        self.maxValue = maxValue
    }

    var body: some View {
        if data.isEmpty {
            // Empty state
            Rectangle()
                .fill(Color.gray.opacity(0.1))
                .frame(height: 60)
                .overlay(
                    Text("No data")
                        .font(.system(size: 9))
                        .foregroundColor(.secondary)
                )
        } else {
            Chart {
                ForEach(data) { point in
                    LineMark(
                        x: .value("Time", point.timestamp),
                        y: .value("Value", point.value)
                    )
                    .foregroundStyle(color)
                    .lineStyle(StrokeStyle(lineWidth: 1.5))

                    AreaMark(
                        x: .value("Time", point.timestamp),
                        y: .value("Value", point.value)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [color.opacity(0.3), color.opacity(0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
            }
            .chartXAxis(.hidden)
            .chartYAxis(showYAxis ? .automatic : .hidden)
            .chartYScale(domain: 0...(maxValue ?? 100))
            .frame(height: 60)
        }
    }
}

/// Larger chart view with more details
struct DetailedChartView: View {
    let data: [HistoricalDataPoint]
    let color: Color
    let title: String
    let unit: String
    let maxValue: Double?

    init(data: [HistoricalDataPoint], color: Color, title: String, unit: String = "%", maxValue: Double? = nil) {
        self.data = data
        self.color = color
        self.title = title
        self.unit = unit
        self.maxValue = maxValue
    }

    var currentValue: Double {
        data.last?.value ?? 0
    }

    var averageValue: Double {
        guard !data.isEmpty else { return 0 }
        return data.map { $0.value }.reduce(0, +) / Double(data.count)
    }

    var maxDataValue: Double {
        data.map { $0.value }.max() ?? 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header with stats
            HStack {
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.secondary)

                Spacer()

                HStack(spacing: 12) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Current")
                            .font(.system(size: 9))
                            .foregroundColor(.secondary.opacity(0.7))
                        Text("\(String(format: "%.1f", currentValue))\(unit)")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.primary)
                    }

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Avg")
                            .font(.system(size: 9))
                            .foregroundColor(.secondary.opacity(0.7))
                        Text("\(String(format: "%.1f", averageValue))\(unit)")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.secondary)
                    }

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Max")
                            .font(.system(size: 9))
                            .foregroundColor(.secondary.opacity(0.7))
                        Text("\(String(format: "%.1f", maxDataValue))\(unit)")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                }
            }

            // Chart
            if data.isEmpty {
                Rectangle()
                    .fill(Color.gray.opacity(0.1))
                    .frame(height: 100)
                    .overlay(
                        Text("Collecting data...")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                    )
            } else {
                Chart {
                    ForEach(data) { point in
                        LineMark(
                            x: .value("Time", point.timestamp),
                            y: .value("Value", point.value)
                        )
                        .foregroundStyle(color)
                        .lineStyle(StrokeStyle(lineWidth: 2))
                        .interpolationMethod(.catmullRom)

                        AreaMark(
                            x: .value("Time", point.timestamp),
                            y: .value("Value", point.value)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [color.opacity(0.4), color.opacity(0.05)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .interpolationMethod(.catmullRom)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { value in
                        AxisGridLine()
                        AxisTick()
                        AxisValueLabel(format: .dateTime.hour().minute())
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading, values: .automatic(desiredCount: 5))
                }
                .chartYScale(domain: 0...(maxValue ?? (maxDataValue * 1.1)))
                .frame(height: 100)
            }
        }
        .padding(12)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
}
