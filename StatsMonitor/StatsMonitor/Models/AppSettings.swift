//
//  AppSettings.swift
//  StatsMonitor
//
//  Centralized app settings with automatic persistence
//

import Foundation
import SwiftUI
import Combine

// MARK: - Menu Bar Display Mode

enum MenuBarDisplayMode: String, CaseIterable {
    case cpu = "CPU"
    case memory = "RAM"
    case network = "Réseau"

    var icon: String {
        switch self {
        case .cpu: return "cpu"
        case .memory: return "memorychip"
        case .network: return "network"
        }
    }
}

@MainActor
class AppSettings: ObservableObject {
    // Singleton instance
    static let shared = AppSettings()

    // MARK: - General Settings

    @AppStorage("refreshInterval") var refreshInterval: Double = 2.0 {
        didSet {
            // Notify observers when refresh interval changes
            NotificationCenter.default.post(
                name: .refreshIntervalChanged,
                object: refreshInterval
            )
        }
    }

    // MARK: - Appearance Settings

    @Published var menuBarDisplayMode: MenuBarDisplayMode {
        didSet {
            UserDefaults.standard.set(menuBarDisplayMode.rawValue, forKey: "menuBarDisplayMode")
        }
    }


    private init() {
        // Load menuBarDisplayMode from UserDefaults
        let savedMode = UserDefaults.standard.string(forKey: "menuBarDisplayMode")
        self.menuBarDisplayMode = MenuBarDisplayMode(rawValue: savedMode ?? "") ?? .cpu
    }

    // MARK: - Reset to Defaults

    func resetToDefaults() {
        refreshInterval = 2.0
        menuBarDisplayMode = .cpu
        // Note: Notification settings are managed by NotificationManager.shared
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let refreshIntervalChanged = Notification.Name("refreshIntervalChanged")
}
