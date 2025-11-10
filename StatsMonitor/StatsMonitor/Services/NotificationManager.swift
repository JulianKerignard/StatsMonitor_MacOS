//
//  NotificationManager.swift
//  StatsMonitor
//
//  Manages system resource alert notifications
//

import Foundation
import Combine
import UserNotifications
import os.log

@MainActor
class NotificationManager: ObservableObject {
    // Singleton instance
    static let shared = NotificationManager()

    // Logger for debugging
    private let logger = Logger(subsystem: "com.statsmonitor.app", category: "NotificationManager")

    // Published settings
    @Published var isEnabled: Bool = true
    @Published var cpuAlertsEnabled: Bool = true
    @Published var memoryAlertsEnabled: Bool = true
    @Published var diskAlertsEnabled: Bool = true
    @Published var cooldownMinutes: Double = 10.0
    @Published var sustainedThresholdSeconds: Double = 6.0

    // Authorization status
    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined

    // State tracking for each resource
    private var alertStates: [ResourceType: ResourceAlertState] = [
        .cpu: ResourceAlertState(resourceType: .cpu),
        .memory: ResourceAlertState(resourceType: .memory),
        .disk: ResourceAlertState(resourceType: .disk)
    ]

    private init() {
        checkAuthorizationStatus()
    }

    // MARK: - Permission Management

    /// Request notification permissions from the user
    func requestPermission() async {
        let center = UNUserNotificationCenter.current()

        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])

            if granted {
                logger.info("Notification permission granted")
                authorizationStatus = .authorized
            } else {
                logger.warning("Notification permission denied")
                authorizationStatus = .denied
            }
        } catch {
            logger.error("Failed to request notification permission: \(error.localizedDescription)")
        }
    }

    /// Check current authorization status
    func checkAuthorizationStatus() {
        let center = UNUserNotificationCenter.current()

        center.getNotificationSettings { [weak self] settings in
            Task { @MainActor in
                self?.authorizationStatus = settings.authorizationStatus

                if settings.authorizationStatus == .authorized {
                    self?.logger.debug("Notifications authorized")
                } else if settings.authorizationStatus == .denied {
                    self?.logger.warning("Notifications denied by user")
                }
            }
        }
    }

    // MARK: - Alert Detection & Sending

    /// Check resource levels and send alerts if needed
    func checkAndSendAlerts(cpu: Double, memory: Double, disk: Double) {
        guard isEnabled && authorizationStatus == .authorized else {
            return
        }

        // Calculate sustained threshold in number of readings (refreshInterval = 2s)
        let sustainedReadings = Int(ceil(sustainedThresholdSeconds / 2.0))

        // Check each resource
        if cpuAlertsEnabled {
            checkResource(.cpu, percentage: cpu, sustainedReadings: sustainedReadings)
        }

        if memoryAlertsEnabled {
            checkResource(.memory, percentage: memory, sustainedReadings: sustainedReadings)
        }

        if diskAlertsEnabled {
            checkResource(.disk, percentage: disk, sustainedReadings: sustainedReadings)
        }
    }

    /// Check a specific resource and send alert if thresholds are met
    private func checkResource(_ resource: ResourceType, percentage: Double, sustainedReadings: Int) {
        guard var state = alertStates[resource] else { return }

        let currentLevel = LoadLevel.from(percentage: percentage)

        // Only track medium and high levels
        if currentLevel == .medium || currentLevel == .high {
            state.incrementHighReadings()

            // Check if we have sustained high usage
            if state.hasSustainedHighUsage(sustainedThresholdReadings: sustainedReadings) {
                // Check if level changed or cooldown expired
                let levelChanged = currentLevel != state.lastLevel
                let cooldownExpired = state.canSendAlert(cooldownMinutes: cooldownMinutes)

                if levelChanged || cooldownExpired {
                    // Send alert
                    sendAlert(for: resource, level: currentLevel, percentage: percentage)

                    // Update state
                    state.markAlertSent(level: currentLevel)
                    state.resetHighReadings()
                }
            }
        } else {
            // Reset counter when level drops back to low
            state.resetHighReadings()
        }

        // Update state in dictionary
        alertStates[resource] = state
    }

    /// Send a notification alert for a resource
    private func sendAlert(for resource: ResourceType, level: LoadLevel, percentage: Double) {
        let content = UNMutableNotificationContent()

        // Configure content based on level
        switch level {
        case .medium:
            content.title = "⚠️ \(resource.displayName) Usage Elevated"
            content.body = "\(resource.displayName) is at \(String(format: "%.1f", percentage))% - Consider closing unused applications"
            content.sound = .default

        case .high:
            content.title = "🔴 \(resource.displayName) Critical"
            content.body = "\(resource.displayName) at \(String(format: "%.1f", percentage))% - Performance may be affected"
            content.sound = .defaultCritical

        case .low:
            return // Don't send alerts for low level
        }

        // Use fixed identifier to replace previous notifications
        let identifier = "\(resource.rawValue.lowercased())-alert"

        // Create request with immediate trigger
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: nil // Immediate delivery
        )

        // Add to notification center
        UNUserNotificationCenter.current().add(request) { [weak self] error in
            if let error = error {
                self?.logger.error("Failed to send \(resource.displayName) alert: \(error.localizedDescription)")
            } else {
                self?.logger.info("Sent \(resource.displayName) alert: \(level.colorName) at \(String(format: "%.1f", percentage))%")
            }
        }
    }

    // MARK: - Testing

    /// Send a test notification
    func sendTestNotification() {
        logger.info("Attempting to send test notification...")

        // Check authorization first
        guard authorizationStatus == .authorized else {
            logger.warning("Cannot send test notification - not authorized. Status: \(String(describing: self.authorizationStatus))")
            return
        }

        let content = UNMutableNotificationContent()
        content.title = "🧪 Test Notification"
        content.body = "StatsMonitor notifications are working correctly!"
        content.sound = .default

        // Add category for better visibility
        content.categoryIdentifier = "TEST_NOTIFICATION"

        let request = UNNotificationRequest(
            identifier: "test-notification-\(UUID().uuidString)",
            content: content,
            trigger: nil
        )

        logger.info("Adding test notification request to center...")

        UNUserNotificationCenter.current().add(request) { [weak self] error in
            if let error = error {
                self?.logger.error("❌ Failed to send test notification: \(error.localizedDescription)")
            } else {
                self?.logger.info("✅ Test notification sent successfully - check macOS Notification Center!")
            }
        }
    }

    // MARK: - Cleanup

    /// Reset all alert states (clear cooldown timers and counters)
    func resetAlertStates() {
        alertStates = [
            .cpu: ResourceAlertState(resourceType: .cpu),
            .memory: ResourceAlertState(resourceType: .memory),
            .disk: ResourceAlertState(resourceType: .disk)
        ]
        logger.info("Reset all alert states")
    }

    /// Remove all pending notifications
    func removeAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        logger.info("Removed all notifications")
    }

    /// Remove specific resource notification
    func removeNotification(for resource: ResourceType) {
        let identifier = "\(resource.rawValue.lowercased())-alert"
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [identifier])
        logger.debug("Removed \(resource.displayName) notification")
    }
}
