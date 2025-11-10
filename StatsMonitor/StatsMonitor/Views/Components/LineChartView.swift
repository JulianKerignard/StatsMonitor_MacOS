//
//  LineChartView.swift
//  StatsMonitor
//
//  Modern line chart with area gradient and animations
//

import SwiftUI
import Charts

struct LineChartView: View {
    let data: [HistoricalDataPoint]
    let title: String
    let color: Color
    let unit: String
    
    @State private var selectedTimeOffset: Double?
    @State private var showGrid = true
    
    private var selectedPoint: HistoricalDataPoint? {
        guard let offset = selectedTimeOffset else { return nil }
        return data.min(by: { abs($0.timeOffset - offset) < abs($1.timeOffset - offset) })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header with stats
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                if let point = selectedPoint {
                    Text("\(String(format: "%.1f", point.value))\(unit)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(color)
                } else if let latest = data.last {
                    Text("\(String(format: "%.1f", latest.value))\(unit)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(color)
                }
            }

            if data.isEmpty {
                emptyState
            } else {
                chart
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(NSColor.controlBackgroundColor))
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }

    private var chart: some View {
        chartBase
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 6)) { value in
                    if let seconds = value.as(Double.self) {
                        AxisValueLabel {
                            Text("\(Int(seconds))s")
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                        }
                        if showGrid {
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [2, 4]))
                                .foregroundStyle(Color.gray.opacity(0.2))
                        }
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: [0, 25, 50, 75, 100]) { value in
                    AxisValueLabel {
                        if let val = value.as(Double.self) {
                            Text("\(Int(val))\(unit)")
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                        }
                    }
                    if showGrid {
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [2, 4]))
                            .foregroundStyle(Color.gray.opacity(0.2))
                    }
                }
            }
            .chartYScale(domain: 0...100)
            .modifier(SelectionModifier(selectedTimeOffset: $selectedTimeOffset))
            .frame(height: 160)
            .animation(.smooth(duration: 0.3), value: data.count)
    }
    
    @ViewBuilder
    private var chartBase: some View {
        Chart {
            ForEach(data) { point in
                // Area gradient
                AreaMark(
                    x: .value("Time", point.timeOffset),
                    y: .value("Value", point.value)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            color.opacity(0.4),
                            color.opacity(0.2),
                            color.opacity(0.05)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)
                
                // Line
                LineMark(
                    x: .value("Time", point.timeOffset),
                    y: .value("Value", point.value)
                )
                .foregroundStyle(color)
                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                .interpolationMethod(.catmullRom)
                
                // Selection point
                if let selectedPoint = selectedPoint, selectedPoint.id == point.id {
                    PointMark(
                        x: .value("Time", point.timeOffset),
                        y: .value("Value", point.value)
                    )
                    .foregroundStyle(color)
                    .symbolSize(100)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 40))
                .foregroundColor(color.opacity(0.4))
            
            Text("Collecting data...")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.secondary)
            
            ProgressView()
                .scaleEffect(0.8)
        }
        .frame(height: 160)
        .frame(maxWidth: .infinity)
    }
}

// ViewModifier pour gérer la compatibilité de version
struct SelectionModifier: ViewModifier {
    @Binding var selectedTimeOffset: Double?
    
    func body(content: Content) -> some View {
        if #available(macOS 14.0, *) {
            content
                .chartXSelection(value: $selectedTimeOffset)
        } else {
            content
        }
    }
}
