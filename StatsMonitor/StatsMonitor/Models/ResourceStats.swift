//
//  ResourceStats.swift
//  StatsMonitor
//
//  Protocol for resource statistics with load level calculation
//

import Foundation
import SwiftUI

/// Load level indicating resource usage intensity
enum LoadLevel {
    case low
    case medium
    case high

    var colorName: String {
        switch self {
        case .low: return "green"
        case .medium: return "orange"
        case .high: return "red"
        }
    }

    /// Returns the SwiftUI Color for this load level
    var color: Color {
        switch self {
        case .low: return .green
        case .medium: return .orange
        case .high: return .red
        }
    }

    /// Creates a LoadLevel from a usage percentage
    /// - Low: 0-60%
    /// - Medium: 60-80%
    /// - High: 80-100%
    static func from(percentage: Double) -> LoadLevel {
        switch percentage {
        case 0..<Constants.ResourceThresholds.lowThreshold: return .low
        case Constants.ResourceThresholds.lowThreshold..<Constants.ResourceThresholds.mediumThreshold: return .medium
        default: return .high
        }
    }
}

/// Protocol for resource statistics that have usage percentage and load level
protocol ResourceStats {
    var usagePercentage: Double { get }
}

extension ResourceStats {
    /// Calculates load level based on usage percentage
    /// Delegates to LoadLevel.from(percentage:) for consistent logic
    var loadLevel: LoadLevel {
        LoadLevel.from(percentage: usagePercentage)
    }
}
