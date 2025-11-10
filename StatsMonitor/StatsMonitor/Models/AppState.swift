//
//  AppState.swift
//  StatsMonitor
//
//  Global app state management
//

import Foundation
import SwiftUI
import Combine

/// Global application state
/// @MainActor ensures all property accesses happen on the main thread, preventing race conditions
@MainActor
class AppState: ObservableObject {
    /// Tracks whether the dashboard window is currently open
    @Published var isDashboardOpen: Bool = false

    /// App launch time for calculating uptime
    let appLaunchTime: Date = Date()

    /// Singleton instance
    static let shared = AppState()

    private init() {}

    /// Toggle dashboard state
    func toggleDashboard() {
        isDashboardOpen.toggle()
    }

    /// Set dashboard state explicitly
    func setDashboard(open: Bool) {
        isDashboardOpen = open
    }
}
