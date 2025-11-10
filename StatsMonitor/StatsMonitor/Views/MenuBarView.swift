//
//  MenuBarView.swift
//  StatsMonitor
//

import SwiftUI
import Combine

enum MonitorTab: String, CaseIterable {
    case cpu = "CPU"
    case memory = "RAM"
    case disk = "Disk"
    case network = "Net"

    var icon: String {
        switch self {
        case .cpu: return "cpu.fill"
        case .memory: return "memorychip.fill"
        case .disk: return "internaldrive.fill"
        case .network: return "network"
        }
    }
}

struct MenuBarView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor
    @StateObject private var appState = AppState.shared
    @Environment(\.openWindow) private var openWindow

    @State private var selectedTab: MonitorTab = .cpu
    @State private var lastUpdateTime: String = "now"

    // Timer task for timestamp updates
    @State private var timerTask: Task<Void, Never>?

    var body: some View {
        VStack(spacing: 0) {
            // Compact header
            HStack(spacing: 8) {
                Image(systemName: "chart.xyaxis.line")
                    .font(.system(size: 14))
                    .foregroundColor(.blue)

                Text("System Stats")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.primary)

                Spacer()

                // Dashboard button with visual feedback
                Button(action: {
                    openWindow(id: "main-window")
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: appState.isDashboardOpen ? "checkmark.circle.fill" : "square.grid.2x2")
                            .font(.system(size: 11))
                        Text(appState.isDashboardOpen ? "Ouvert" : "Dashboard")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(appState.isDashboardOpen ? Color.green : Color.blue)
                    .cornerRadius(6)
                    .animation(.easeInOut(duration: 0.2), value: appState.isDashboardOpen)
                }
                .buttonStyle(.plain)
                .keyboardShortcut("d", modifiers: .command)
                .help(appState.isDashboardOpen ? "Dashboard déjà ouvert (⌘D)" : "Ouvrir le Dashboard (⌘D)")
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color(NSColor.controlBackgroundColor))

            Divider()

            // Tab selector
            HStack(spacing: 6) {
                ForEach(MonitorTab.allCases, id: \.self) { tab in
                    tabButton(tab)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.gray.opacity(0.05))

            Divider()

            // Detailed view based on selected tab
            ScrollView {
                Group {
                    switch selectedTab {
                    case .cpu:
                        detailedCPUView()
                    case .memory:
                        detailedMemoryView()
                    case .disk:
                        detailedDiskView()
                    case .network:
                        detailedNetworkView()
                    }
                }
                .padding(.vertical, 12)
                .transition(.opacity)
            }
            .frame(minHeight: 200, maxHeight: 380)

            Divider()

            // Compact footer avec plus d'options
            VStack(spacing: 0) {
                // Status row with dynamic percentage based on selected tab
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 6, height: 6)

                    Text(currentTabStatusText())
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.primary)
                        .fixedSize()

                    Spacer()

                    // Icon generator button (disabled until files are added)
                    Button(action: {
                        let alert = NSAlert()
                        alert.messageText = "Générateur d'icône"
                        alert.informativeText = "Ajoutez AppIconPreviewView.swift et AppIconGenerator.swift au projet pour activer cette fonctionnalité."
                        alert.alertStyle = .informational
                        alert.addButton(withTitle: "OK")
                        alert.runModal()
                        
                        // Uncomment when files are added:
                        // openWindow(id: "icon-generator")
                    }) {
                        Image(systemName: "app.badge")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("Générateur d'icône")
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color(NSColor.windowBackgroundColor))

                Divider()
                
                // Menu actions
                VStack(spacing: 0) {
                    Divider()
                        .padding(.horizontal, 14)
                    
                    menuButton(
                        icon: "arrow.clockwise",
                        title: "Actualiser",
                        action: { refreshStats() }
                    )

                    Divider()
                        .padding(.horizontal, 14)

                    menuButton(
                        icon: "bell.badge.fill",
                        title: "Notifications...",
                        action: { openWindow(id: "notification-settings") }
                    )

                    Divider()
                        .padding(.horizontal, 14)

                    menuButton(
                        icon: "gearshape",
                        title: "Préférences...",
                        action: { openWindow(id: "preferences") }
                    )

                    Divider()
                        .padding(.horizontal, 14)

                    menuButton(
                        icon: "info.circle",
                        title: "À propos",
                        action: { showAbout() }
                    )
                    
                    Divider()
                    
                    menuButton(
                        icon: "power",
                        title: "Quitter StatsMonitor",
                        action: { NSApplication.shared.terminate(nil) },
                        isDestructive: true
                    )
                }
                .background(Color.gray.opacity(0.03))
            }
        }
        .frame(width: 280)
        .task {
            // Task-based timer with automatic cancellation
            while !Task.isCancelled {
                lastUpdateTime = timeAgo(systemMonitor.stats.timestamp)
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    private func compactStatCard(icon: String, title: String, value: String, subtitle: String, percentage: Double, color: Color) -> some View {
        HStack(spacing: 12) {
            // Icon with circular background
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 36, height: 36)

                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(color)
            }

            // Info
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)

                Text(value)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)

                Text(subtitle)
                    .font(.system(size: 9))
                    .foregroundColor(.secondary.opacity(0.7))
            }

            Spacer()

            // Percentage badge
            VStack(spacing: 4) {
                Text(String(format: "%.0f%%", percentage))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(color)

                // Mini progress indicator
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(color.opacity(0.2))
                        .frame(width: 40, height: 4)

                    Capsule()
                        .fill(color)
                        .frame(width: 40 * CGFloat(min(percentage, 100) / 100), height: 4)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private func tabButton(_ tab: MonitorTab) -> some View {
        Button(action: {
            selectedTab = tab
        }) {
            HStack(spacing: 4) {
                Image(systemName: tab.icon)
                    .font(.system(size: 9))
                Text(tab.rawValue)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundColor(selectedTab == tab ? .white : .secondary)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(selectedTab == tab ? Color.blue : Color.clear)
            .cornerRadius(6)
            .contentShape(Rectangle()) // Agrandit la zone cliquable à tout le frame
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.2), value: selectedTab)
    }

    private func detailedCPUView() -> some View {
        DetailedCPUView()
            .environmentObject(systemMonitor)
    }

    private func detailedMemoryView() -> some View {
        DetailedMemoryView()
            .environmentObject(systemMonitor)
    }

    private func detailedDiskView() -> some View {
        DetailedDiskView()
            .environmentObject(systemMonitor)
    }
    
    private func detailedNetworkView() -> some View {
        DetailedNetworkView()
            .environmentObject(systemMonitor)
    }

    private func timeAgo(_ date: Date) -> String {
        let seconds = Int(-date.timeIntervalSinceNow)
        if seconds < 5 {
            return "now"
        } else {
            return "\(seconds)s ago"
        }
    }

    private func currentTabStatusText() -> String {
        switch selectedTab {
        case .cpu:
            let percentage = systemMonitor.stats.cpu.usagePercentage
            return String(format: "CPU: %.1f%% • Updated \(lastUpdateTime)", percentage)

        case .memory:
            let percentage = systemMonitor.stats.memory.usagePercentage
            return String(format: "RAM: %.1f%% • Updated \(lastUpdateTime)", percentage)

        case .disk:
            let percentage = systemMonitor.stats.disk.usagePercentage
            return String(format: "Disk: %.1f%% • Updated \(lastUpdateTime)", percentage)

        case .network:
            let uploadMBps = systemMonitor.stats.network.uploadMBps
            let downloadMBps = systemMonitor.stats.network.downloadMBps

            if uploadMBps >= 0.1 || downloadMBps >= 0.1 {
                return String(format: "Net: ↑%.1f MB/s ↓%.1f MB/s", uploadMBps, downloadMBps)
            } else {
                let uploadKBps = systemMonitor.stats.network.uploadBytesPerSecond / 1_024
                let downloadKBps = systemMonitor.stats.network.downloadBytesPerSecond / 1_024
                return String(format: "Net: ↑%.0f KB/s ↓%.0f KB/s", uploadKBps, downloadKBps)
            }
        }
    }
    
    // MARK: - Menu Actions
    
    private func menuButton(icon: String, title: String, action: @escaping () -> Void, isDestructive: Bool = false) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 13))
                    .foregroundColor(isDestructive ? .red : .primary)
                    .frame(width: 20)
                
                Text(title)
                    .font(.system(size: 12))
                    .foregroundColor(isDestructive ? .red : .primary)
                
                Spacer()
            }
            .contentShape(Rectangle())
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
        .buttonStyle(.plain)
        .background(
            Color.clear
                .contentShape(Rectangle())
        )
        .onHover { isHovered in
            if isHovered {
                NSCursor.pointingHand.push()
            } else {
                NSCursor.pop()
            }
        }
    }
    
    private func refreshStats() {
        // Force refresh
        systemMonitor.forceUpdate()
    }

    private func showAbout() {
        let alert = NSAlert()
        alert.messageText = "StatsMonitor"
        alert.informativeText = """
        Version 1.0
        
        Moniteur de performances système pour macOS.
        
        © 2025 Julian Kerignard
        """
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        
        // Ajouter une icône personnalisée si disponible
        if let appIcon = NSImage(named: "AppIcon") {
            alert.icon = appIcon
        }
        
        alert.runModal()
    }
}
