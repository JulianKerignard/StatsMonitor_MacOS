//
//  PreferencesView.swift
//  StatsMonitor
//
//  App preferences window
//

import SwiftUI
import ServiceManagement

struct PreferencesView: View {
    @ObservedObject private var appSettings = AppSettings.shared
    @ObservedObject private var launchAtLoginManager = LaunchAtLoginManager.shared
    @EnvironmentObject var systemMonitor: SystemMonitor

    @State private var selectedTab: PreferenceTab = .general
    
    enum PreferenceTab: String, CaseIterable {
        case general = "Général"
        case appearance = "Apparence"
        case advanced = "Avancé"

        var icon: String {
            switch self {
            case .general: return "gearshape"
            case .appearance: return "paintbrush"
            case .advanced: return "slider.horizontal.3"
            }
        }
    }
    
    var body: some View {
        HSplitView {
            // Sidebar
            sidebar
                .frame(width: 150)
            
            // Content
            ScrollView {
                contentView
                    .padding(24)
            }
            .frame(minWidth: 400)
        }
        .frame(width: 600, height: 450)
    }
    
    // MARK: - Sidebar
    
    private var sidebar: some View {
        VStack(spacing: 0) {
            ForEach(PreferenceTab.allCases, id: \.self) { tab in
                Button(action: {
                    withAnimation(.smooth(duration: 0.2)) {
                        selectedTab = tab
                    }
                }) {
                    HStack(spacing: 10) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 14))
                            .foregroundColor(selectedTab == tab ? .white : .secondary)
                            .frame(width: 20)
                        
                        Text(tab.rawValue)
                            .font(.system(size: 13))
                            .foregroundColor(selectedTab == tab ? .white : .primary)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(
                        selectedTab == tab ? Color.accentColor : Color.clear
                    )
                    .cornerRadius(6)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 8)
            }
            
            Spacer()
        }
        .padding(.vertical, 16)
        .background(Color(NSColor.controlBackgroundColor))
    }
    
    // MARK: - Content
    
    @ViewBuilder
    private var contentView: some View {
        switch selectedTab {
        case .general:
            generalSettings
        case .appearance:
            appearanceSettings
        case .advanced:
            advancedSettings
        }
    }
    
    // MARK: - General Settings
    
    private var generalSettings: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Général")
                .font(.system(size: 20, weight: .bold))
            
            Divider()
            
            // Launch at login
            VStack(alignment: .leading, spacing: 8) {
                Toggle(isOn: Binding(
                    get: { launchAtLoginManager.isEnabled },
                    set: { _ in launchAtLoginManager.toggle() }
                )) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Lancer au démarrage")
                            .font(.system(size: 13, weight: .medium))

                        Text("StatsMonitor se lancera automatiquement au démarrage de macOS")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                }
                .toggleStyle(.switch)
            }
            .padding(.vertical, 8)
            
            Divider()
            
            // Refresh interval
            VStack(alignment: .leading, spacing: 12) {
                Text("Intervalle de rafraîchissement")
                    .font(.system(size: 13, weight: .medium))

                HStack(spacing: 12) {
                    Slider(value: $appSettings.refreshInterval, in: 1...5, step: 0.5)

                    Text(String(format: "%.1f s", appSettings.refreshInterval))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.secondary)
                        .frame(width: 50, alignment: .trailing)
                        .monospacedDigit()
                }
                
                Text("Fréquence de mise à jour des statistiques système")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 8)
            
            Spacer()
            
            // Reset button
            Button(action: resetToDefaults) {
                Label("Réinitialiser les préférences", systemImage: "arrow.counterclockwise")
                    .font(.system(size: 12))
            }
            .buttonStyle(.bordered)
        }
    }
    
    // MARK: - Appearance Settings
    
    private var appearanceSettings: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Apparence")
                .font(.system(size: 20, weight: .bold))

            Divider()

            // Menu bar display mode selector
            VStack(alignment: .leading, spacing: 12) {
                Text("Affichage dans l'icône de la barre de menu")
                    .font(.system(size: 13, weight: .medium))

                Picker("", selection: $appSettings.menuBarDisplayMode) {
                    ForEach(MenuBarDisplayMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                Text("Choisissez quelle statistique afficher dans l'icône de la barre de menu")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 8)


            Divider()
            
            // Icon preview
            VStack(alignment: .leading, spacing: 12) {
                Text("Aperçu de l'icône")
                    .font(.system(size: 13, weight: .medium))

                if appSettings.menuBarDisplayMode == .network {
                    // Network preview
                    HStack(spacing: 16) {
                        networkPreview(upload: 0.5, download: 2.3, label: "Faible")
                        networkPreview(upload: 5.2, download: 15.8, label: "Moyen")
                        networkPreview(upload: 25.1, download: 50.3, label: "Élevé")
                    }
                } else {
                    // Percentage-based preview (CPU/Memory)
                    HStack(spacing: 16) {
                        iconPreview(value: 25, label: "25%")
                        iconPreview(value: 50, label: "50%")
                        iconPreview(value: 75, label: "75%")
                        iconPreview(value: 95, label: "95%")
                    }
                }
            }
            .padding(.vertical, 8)
            
            Spacer()
        }
    }
    
    private func iconPreview(value: Double, label: String) -> some View {
        VStack(spacing: 8) {
            // Create dummy stats based on current mode
            let cpuValue = appSettings.menuBarDisplayMode == .cpu ? value : 0
            let memoryValue = appSettings.menuBarDisplayMode == .memory ? value : 0

            let previewStats = SystemStats(
                cpu: CPUStats(
                    usagePercentage: cpuValue,
                    systemPercentage: cpuValue * 0.6,
                    userPercentage: cpuValue * 0.4,
                    idlePercentage: 100 - cpuValue,
                    coreCount: 8,
                    perCoreStats: []
                ),
                memory: MemoryStats(
                    totalGB: 16,
                    usedGB: (memoryValue / 100) * 16,
                    freeGB: ((100 - memoryValue) / 100) * 16,
                    pressurePercentage: memoryValue
                ),
                disk: DiskStats(totalGB: 500, usedGB: 250, freeGB: 250, volumeName: "Macintosh HD"),
                network: NetworkStats.zero
            )

            DynamicMenuBarIcon(stats: previewStats, mode: appSettings.menuBarDisplayMode)
                .frame(width: 60, height: 44)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)

            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
    }

    private func networkPreview(upload: Double, download: Double, label: String) -> some View {
        VStack(spacing: 8) {
            let previewStats = SystemStats(
                cpu: CPUStats(usagePercentage: 0, systemPercentage: 0, userPercentage: 0, idlePercentage: 100, coreCount: 8, perCoreStats: []),
                memory: MemoryStats(totalGB: 16, usedGB: 8, freeGB: 8, pressurePercentage: 50),
                disk: DiskStats(totalGB: 500, usedGB: 250, freeGB: 250, volumeName: "Macintosh HD"),
                network: NetworkStats(
                    uploadBytesPerSecond: upload * 1_048_576,
                    downloadBytesPerSecond: download * 1_048_576,
                    totalBytesSent: 0,
                    totalBytesReceived: 0
                )
            )

            DynamicMenuBarIcon(stats: previewStats, mode: .network)
                .frame(width: 100, height: 44)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)

            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Notification Settings


    // MARK: - Advanced Settings
    
    private var advancedSettings: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Avancé")
                .font(.system(size: 20, weight: .bold))
            
            Divider()
            
            VStack(alignment: .leading, spacing: 16) {
                infoRow(
                    icon: "info.circle",
                    title: "Version",
                    value: getAppVersion(),
                    color: .blue
                )
                
                infoRow(
                    icon: "memorychip",
                    title: "Utilisation mémoire de l'app",
                    value: formatMemoryUsage(),
                    color: .orange
                )
                
                infoRow(
                    icon: "clock",
                    title: "Temps de fonctionnement",
                    value: formatUptime(),
                    color: .green
                )
            }
            
            Divider()
            
            // Cache controls
            VStack(alignment: .leading, spacing: 12) {
                Text("Cache")
                    .font(.system(size: 13, weight: .medium))
                
                HStack(spacing: 12) {
                    Button(action: clearCache) {
                        Label("Vider le cache", systemImage: "trash")
                            .font(.system(size: 12))
                    }
                    .buttonStyle(.bordered)
                    
                    Button(action: clearHistory) {
                        Label("Effacer l'historique", systemImage: "clock.arrow.circlepath")
                            .font(.system(size: 12))
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding(.vertical, 8)
            
            Spacer()
            
            // Links
            HStack(spacing: 16) {
                if let githubURL = URL(string: "https://github.com") {
                    Link(destination: githubURL) {
                        Label("GitHub", systemImage: "link")
                            .font(.system(size: 11))
                    }
                }

                if let supportURL = URL(string: "https://support.apple.com") {
                    Link(destination: supportURL) {
                        Label("Support", systemImage: "questionmark.circle")
                            .font(.system(size: 11))
                    }
                }
            }
        }
    }
    
    private func infoRow(icon: String, title: String, value: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
                .frame(width: 24)
            
            Text(title)
                .font(.system(size: 13))
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.primary)
                .monospacedDigit()
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - Actions
    
    private func resetToDefaults() {
        appSettings.resetToDefaults()
        launchAtLoginManager.disable()
    }

    private func testNotification() {
        NotificationManager.shared.sendTestNotification()
    }
    
    private func clearCache() {
        // Reset notification alert states and clear pending notifications
        NotificationManager.shared.resetAlertStates()
        NotificationManager.shared.removeAllNotifications()

        let alert = NSAlert()
        alert.messageText = "Cache vidé"
        alert.informativeText = "Les états d'alerte et les notifications en attente ont été réinitialisés."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
    
    private func clearHistory() {
        // Clear all monitoring history
        systemMonitor.clearHistory()

        let alert = NSAlert()
        alert.messageText = "Historique effacé"
        alert.informativeText = "L'historique des statistiques (CPU, RAM, Disque, Réseau) a été effacé avec succès."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
    
    private func formatMemoryUsage() -> String {
        let task = mach_task_self_
        var info = task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<task_basic_info>.size) / 4
        
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(task, task_flavor_t(TASK_BASIC_INFO), $0, &count)
            }
        }
        
        if result == KERN_SUCCESS {
            let usedMB = Double(info.resident_size) / 1024.0 / 1024.0
            return String(format: "%.1f MB", usedMB)
        }
        
        return "N/A"
    }
    
    private func getAppVersion() -> String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    private func formatUptime() -> String {
        // Calculate app uptime using launch time from AppState
        let launchTime = AppState.shared.appLaunchTime
        let uptime = Date().timeIntervalSince(launchTime)

        let hours = Int(uptime) / 3600
        let minutes = (Int(uptime) % 3600) / 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes) min"
        }
    }
}

#Preview {
    PreferencesView()
        .environmentObject(SystemMonitor())
}
