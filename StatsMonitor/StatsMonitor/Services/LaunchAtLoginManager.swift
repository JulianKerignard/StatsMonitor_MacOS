//
//  LaunchAtLoginManager.swift
//  StatsMonitor
//
//  Manages "Launch at Login" functionality using ServiceManagement framework
//

import Foundation
import Combine
import ServiceManagement
import os.log

@MainActor
class LaunchAtLoginManager: ObservableObject {
    // Singleton instance
    static let shared = LaunchAtLoginManager()

    // Logger for debugging
    private let logger = Logger(subsystem: "com.statsmonitor.app", category: "LaunchAtLogin")

    // Published state
    @Published var isEnabled: Bool = false

    private init() {
        checkStatus()
    }

    // MARK: - Status Check

    /// Check if launch at login is currently enabled
    func checkStatus() {
        let status = SMAppService.mainApp.status
        isEnabled = (status == .enabled)

        logger.debug("Launch at login status: \(String(describing: status))")
    }

    // MARK: - Toggle

    /// Toggle launch at login state
    func toggle() {
        do {
            if isEnabled {
                // Disable launch at login
                try SMAppService.mainApp.unregister()
                logger.info("✅ Launch at login disabled")
            } else {
                // Enable launch at login
                try SMAppService.mainApp.register()
                logger.info("✅ Launch at login enabled")
            }

            // Update state
            checkStatus()
        } catch {
            logger.error("❌ Failed to toggle launch at login: \(error.localizedDescription)")

            // Revert state on error
            checkStatus()
        }
    }

    /// Enable launch at login
    func enable() {
        if !isEnabled {
            toggle()
        }
    }

    /// Disable launch at login
    func disable() {
        if isEnabled {
            toggle()
        }
    }
}
