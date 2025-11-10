//
//  ColorExtensions.swift
//  StatsMonitor
//
//  Shared color utilities for system stats
//

import SwiftUI

extension Color {
    /// Returns a color based on percentage thresholds for system resource usage
    /// - Parameter percentage: Usage percentage (0-100)
    /// - Returns: Green (<60%), Orange (60-80%), Red (>80%)
    /// - Note: Delegates to LoadLevel.from(percentage:) to avoid code duplication
    static func forUsagePercentage(_ percentage: Double) -> Color {
        return LoadLevel.from(percentage: percentage).color
    }
}
