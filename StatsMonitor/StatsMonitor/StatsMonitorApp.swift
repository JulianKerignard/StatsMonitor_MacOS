//
//  StatsMonitorApp.swift
//  StatsMonitor
//
//  Created by Julian Kerignard on 08/11/2025.
//

import SwiftUI

@main
struct StatsMonitorApp: App {
    @StateObject private var systemMonitor = SystemMonitor()
    @StateObject private var appSettings = AppSettings.shared

    var body: some Scene {
        MenuBarExtra {
            MenuBarView()
                .environmentObject(systemMonitor)
                .task {
                    // Request notification permissions on first launch
                    await NotificationManager.shared.requestPermission()
                }
        } label: {
            DynamicMenuBarIcon(
                stats: systemMonitor.stats,
                mode: appSettings.menuBarDisplayMode
            )
        }
        .menuBarExtraStyle(.window)

        // Dashboard Window - Single instance only (like Steam/Claude Desktop)
        Window("Stats Monitor", id: "main-window") {
            MainWindowView()
                .environmentObject(systemMonitor)
        }
        .defaultSize(width: 900, height: 700)
        .defaultPosition(.center)
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)

        // Notification Settings Window
        Window("Notifications", id: "notification-settings") {
            NotificationSettingsView()
        }
        .defaultSize(width: 500, height: 600)
        .windowResizability(.contentSize)

        // Preferences Window
        Window("Préférences", id: "preferences") {
            PreferencesView()
                .environmentObject(systemMonitor)
        }
        .defaultSize(width: 600, height: 450)
        .windowResizability(.contentSize)
        .commandsRemoved() // Remove menu bar for cleaner look
    }
}
