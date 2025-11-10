//
//  HistoricalDataPoint.swift
//  StatsMonitor
//
//  Historical data point for charts
//

import Foundation

struct HistoricalDataPoint: Identifiable {
    let id = UUID()
    let timestamp: Date
    let value: Double

    var timeOffset: TimeInterval {
        -timestamp.timeIntervalSinceNow
    }
}

struct HistoricalData {
    private var points: [HistoricalDataPoint] = []
    private let maxPoints: Int

    init(maxPoints: Int = Constants.History.maxDataPoints) {
        self.maxPoints = maxPoints
    }

    mutating func append(_ value: Double) {
        let point = HistoricalDataPoint(timestamp: Date(), value: value)
        points.append(point)

        // Keep only the last maxPoints (O(1) instead of O(n) removeFirst)
        if points.count > maxPoints {
            points = Array(points.suffix(maxPoints))
        }
    }

    var allPoints: [HistoricalDataPoint] {
        points
    }

    var isEmpty: Bool {
        points.isEmpty
    }
}
