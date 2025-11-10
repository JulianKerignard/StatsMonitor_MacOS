//
//  ResourceAlertState.swift
//  StatsMonitor
//
//  State tracking for resource alert notifications
//

import Foundation

/// Type of system resource being monitored
enum ResourceType: String, CaseIterable {
    case cpu = "CPU"
    case memory = "RAM"
    case disk = "Disk"

    var displayName: String {
        return self.rawValue
    }

    var icon: String {
        switch self {
        case .cpu: return "cpu.fill"
        case .memory: return "memorychip.fill"
        case .disk: return "internaldrive.fill"
        }
    }
}

/// Tracks the alert state for a specific resource
struct ResourceAlertState {
    let resourceType: ResourceType
    var lastAlertTime: Date?
    var lastLevel: LoadLevel
    var consecutiveHighReadings: Int

    init(resourceType: ResourceType) {
        self.resourceType = resourceType
        self.lastAlertTime = nil
        self.lastLevel = .low
        self.consecutiveHighReadings = 0
    }

    /// Check if enough time has passed since last alert (cooldown)
    func canSendAlert(cooldownMinutes: Double) -> Bool {
        guard let lastAlert = lastAlertTime else {
            return true // Never sent alert before
        }

        let elapsed = Date().timeIntervalSince(lastAlert)
        return elapsed >= (cooldownMinutes * 60)
    }

    /// Update state after sending an alert
    mutating func markAlertSent(level: LoadLevel) {
        self.lastAlertTime = Date()
        self.lastLevel = level
    }

    /// Increment consecutive high readings counter
    mutating func incrementHighReadings() {
        consecutiveHighReadings += 1
    }

    /// Reset consecutive high readings counter
    mutating func resetHighReadings() {
        consecutiveHighReadings = 0
    }

    /// Check if we have enough sustained high readings
    func hasSustainedHighUsage(sustainedThresholdReadings: Int) -> Bool {
        return consecutiveHighReadings >= sustainedThresholdReadings
    }
}
