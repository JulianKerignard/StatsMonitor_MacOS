//
//  MainWindowView.swift
//  StatsMonitor
//
//  Main dashboard window with tabs
//

import SwiftUI
import AppKit

struct MainWindowView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor
    @StateObject private var appState = AppState.shared
    @State private var selectedTab: MonitorTab = .cpu
    @State private var window: NSWindow?

    var body: some View {
        VStack(spacing: 0) {
            // Header compact
            header

            Divider()

            // Tab bar
            tabBar

            Divider()

            // Contenu selon l'onglet sélectionné
            Group {
                switch selectedTab {
                case .cpu:
                    cpuDetailView()
                case .memory:
                    memoryDetailView()
                case .disk:
                    diskDetailView()
                case .network:
                    networkDetailView()
                }
            }
            .transition(.opacity)
            .animation(.easeInOut(duration: 0.2), value: selectedTab)
        }
        .frame(minWidth: 900, minHeight: 700)
        .background(Color(NSColor.windowBackgroundColor))
        .configureDashboardWindow()
        .onAppear {
            appState.setDashboard(open: true)

            // Force window to front when opened
            NSApplication.shared.activate(ignoringOtherApps: true)
        }
        .onDisappear {
            appState.setDashboard(open: false)
        }
    }

    private var header: some View {
        HStack(spacing: 20) {
            // Icon avec gradient
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue, Color.blue.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                    .shadow(color: Color.blue.opacity(0.3), radius: 8, x: 0, y: 4)
                
                Image(systemName: "chart.xyaxis.line")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Stats Monitor")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primary)
                
                Text("System Performance Dashboard")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Status indicator
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color.green.opacity(0.2))
                        .frame(width: 20, height: 20)
                    
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                }
                
                Text("Live")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.green)
                
                Text(formattedTime(systemMonitor.stats.timestamp))
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .monospacedDigit()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.green.opacity(0.08))
            .cornerRadius(8)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background(Color(NSColor.controlBackgroundColor))
    }
    
    private var tabBar: some View {
        HStack(spacing: 8) {
            ForEach(MonitorTab.allCases, id: \.self) { tab in
                tabButton(tab)
            }
            
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(Color.gray.opacity(0.03))
    }
    
    private func tabButton(_ tab: MonitorTab) -> some View {
        Button(action: {
            withAnimation(.smooth(duration: 0.3)) {
                selectedTab = tab
            }
        }) {
            HStack(spacing: 10) {
                Image(systemName: tab.icon)
                    .font(.system(size: 16))
                Text(tab.rawValue)
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(selectedTab == tab ? .white : .primary)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(selectedTab == tab ? Color.blue : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Tab Content Views
    
    private func cpuDetailView() -> some View {
        ScrollView {
            VStack(spacing: 24) {
                // Stats card
                quickStatCard(
                    icon: "cpu",
                    title: "CPU",
                    value: systemMonitor.stats.cpu.formattedUsage,
                    percentage: systemMonitor.stats.cpu.usagePercentage,
                    color: Color.forUsagePercentage(systemMonitor.stats.cpu.usagePercentage)
                )
                .id("cpu-stat-card")
                
                // Chart
                CPUChartView(
                    data: systemMonitor.cpuHistory,
                    currentValue: systemMonitor.stats.cpu.usagePercentage,
                    cores: systemMonitor.stats.cpu.perCoreStats,
                    coreCount: systemMonitor.stats.cpu.coreCount
                )
                .id("cpu-chart")
                
                // Top processes
                Text("Top Processes")
                    .font(.system(size: 18, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                DetailedCPUView()
                    .environmentObject(systemMonitor)
                    .id("cpu-processes")
            }
            .padding(24)
        }
        .scrollDisabled(false)
    }
    
    private func memoryDetailView() -> some View {
        ScrollView {
            VStack(spacing: 24) {
                // Stats card
                quickStatCard(
                    icon: "memorychip",
                    title: "Memory",
                    value: systemMonitor.stats.memory.formattedUsage,
                    percentage: systemMonitor.stats.memory.usagePercentage,
                    color: Color.forUsagePercentage(systemMonitor.stats.memory.usagePercentage)
                )
                .id("memory-stat-card")
                
                // Chart
                MemoryChartView(
                    data: systemMonitor.memoryHistory,
                    currentValue: systemMonitor.stats.memory.usagePercentage,
                    currentFormatted: systemMonitor.stats.memory.formattedUsage
                )
                .id("memory-chart")
                
                // Detailed breakdown
                Text("Memory Breakdown")
                    .font(.system(size: 18, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                DetailedMemoryView()
                    .environmentObject(systemMonitor)
                    .id("memory-breakdown")
            }
            .padding(24)
        }
        .scrollDisabled(false)
    }
    
    private func diskDetailView() -> some View {
        ScrollView {
            VStack(spacing: 24) {
                // Stats card
                quickStatCard(
                    icon: "internaldrive",
                    title: "Disk",
                    value: systemMonitor.stats.disk.formattedUsage,
                    percentage: systemMonitor.stats.disk.usagePercentage,
                    color: Color.forUsagePercentage(systemMonitor.stats.disk.usagePercentage)
                )
                
                // Chart
                VStack(spacing: 0) {
                    HStack {
                        Image(systemName: "internaldrive")
                            .font(.system(size: 24))
                            .foregroundColor(Color.forUsagePercentage(systemMonitor.stats.disk.usagePercentage))
                        
                        Text("Disk Usage")
                            .font(.system(size: 18, weight: .bold))
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(systemMonitor.stats.disk.formattedUsage)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color.forUsagePercentage(systemMonitor.stats.disk.usagePercentage))
                            Text(String(format: "%.1f%%", systemMonitor.stats.disk.usagePercentage))
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.bottom, 16)

                    LineChartView(
                        data: systemMonitor.diskHistory.allPoints,
                        title: "Last 60 seconds",
                        color: Color.forUsagePercentage(systemMonitor.stats.disk.usagePercentage),
                        unit: "%"
                    )
                }
                
                // Top apps
                Text("Storage Usage")
                    .font(.system(size: 18, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                DetailedDiskView()
                    .environmentObject(systemMonitor)
            }
            .padding(24)
        }
        .scrollDisabled(false)
    }
    
    private func networkDetailView() -> some View {
        ScrollView {
            VStack(spacing: 24) {
                // Network card
                networkCard()
                
                // Upload chart
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.green)
                        
                        Text("Upload")
                            .font(.system(size: 18, weight: .bold))
                        
                        Spacer()
                        
                        Text(systemMonitor.stats.network.formattedUpload)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.green)
                            .monospacedDigit()
                    }
                    .padding(.bottom, 8)
                    
                    LineChartView(
                        data: systemMonitor.uploadHistory.allPoints,
                        title: "Last 60 seconds",
                        color: .green,
                        unit: " MB/s"
                    )
                }
                
                // Download chart
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.blue)
                        
                        Text("Download")
                            .font(.system(size: 18, weight: .bold))
                        
                        Spacer()
                        
                        Text(systemMonitor.stats.network.formattedDownload)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.blue)
                            .monospacedDigit()
                    }
                    .padding(.bottom, 8)
                    
                    LineChartView(
                        data: systemMonitor.downloadHistory.allPoints,
                        title: "Last 60 seconds",
                        color: .blue,
                        unit: " MB/s"
                    )
                }
                
                // Session stats
                VStack(alignment: .leading, spacing: 12) {
                    Text("Session Total")
                        .font(.system(size: 18, weight: .bold))
                    
                    HStack(spacing: 40) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "arrow.up")
                                    .foregroundColor(.green)
                                Text("Uploaded")
                                    .font(.system(size: 14))
                                    .foregroundColor(.secondary)
                            }
                            Text(systemMonitor.stats.network.totalBytesSent.formattedBytes())
                                .font(.system(size: 20, weight: .bold))
                                .monospacedDigit()
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "arrow.down")
                                    .foregroundColor(.blue)
                                Text("Downloaded")
                                    .font(.system(size: 14))
                                    .foregroundColor(.secondary)
                            }
                            Text(systemMonitor.stats.network.totalBytesReceived.formattedBytes())
                                .font(.system(size: 20, weight: .bold))
                                .monospacedDigit()
                        }
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(NSColor.controlBackgroundColor))
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                )
            }
            .padding(24)
        }
        .scrollDisabled(false)
    }
    
    // MARK: - Shared Components
    
    private func quickStatCard(icon: String, title: String, value: String, percentage: Double, color: Color) -> some View {
        VStack(spacing: 16) {
            // Header with icon and percentage
            HStack {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(color)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(String(format: "%.0f%%", percentage))
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(color)
                        .monospacedDigit()
                    
                    // Trend indicator
                    HStack(spacing: 4) {
                        Image(systemName: percentage > 50 ? "arrow.up.right" : "arrow.down.right")
                            .font(.system(size: 10, weight: .bold))
                        Text(percentage > 50 ? "High" : "Normal")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundColor(percentage > 80 ? .red : percentage > 60 ? .orange : .green)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill((percentage > 80 ? Color.red : percentage > 60 ? Color.orange : Color.green).opacity(0.15))
                    )
                }
            }

            // Info section
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Modern progress bar with glow
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background track
                    RoundedRectangle(cornerRadius: 6)
                        .fill(color.opacity(0.15))
                        .frame(height: 10)
                    
                    // Progress fill with gradient and glow
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [color, color.opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: geometry.size.width * CGFloat(min(percentage, 100) / 100),
                            height: 10
                        )
                        .shadow(color: color.opacity(0.5), radius: 4, x: 0, y: 0)
                        .animation(.smooth(duration: 0.5), value: percentage)
                    
                    // Shimmer effect
                    if percentage > 0 {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(
                                LinearGradient(
                                    colors: [.clear, .white.opacity(0.3), .clear],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(
                                width: geometry.size.width * CGFloat(min(percentage, 100) / 100),
                                height: 10
                            )
                            .mask(
                                RoundedRectangle(cornerRadius: 6)
                                    .frame(width: geometry.size.width * CGFloat(min(percentage, 100) / 100))
                            )
                    }
                }
            }
            .frame(height: 10)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(NSColor.controlBackgroundColor))
                .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(
                    LinearGradient(
                        colors: [color.opacity(0.3), color.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .scaleEffect(1.0)
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: percentage)
    }
    
    private func networkCard() -> some View {
        HStack(spacing: 24) {
            // Icon avec effet de glow pulsant
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.2))
                    .frame(width: 60, height: 60)
                    .blur(radius: 10)
                    .scaleEffect(1.2)
                
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.blue.opacity(0.3), Color.blue.opacity(0.1)],
                            center: .center,
                            startRadius: 5,
                            endRadius: 30
                        )
                    )
                    .frame(width: 50, height: 50)
                
                Image(systemName: "network")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(.blue)
                    .shadow(color: .blue.opacity(0.3), radius: 4)
            }
            
            // Upload avec animation
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(Color.green.opacity(0.15))
                            .frame(width: 24, height: 24)
                        
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.green)
                    }
                    
                    Text("Upload")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }
                
                Text(systemMonitor.stats.network.formattedUpload)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                    .monospacedDigit()
            }
            
            Spacer()
            
            // Divider animé
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [.clear, .blue.opacity(0.3), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 1, height: 50)
            
            Spacer()
            
            // Download avec animation
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(Color.blue.opacity(0.15))
                            .frame(width: 24, height: 24)
                        
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.blue)
                    }
                    
                    Text("Download")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }
                
                Text(systemMonitor.stats.network.formattedDownload)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                    .monospacedDigit()
            }
        }
        .padding(24)
        .background(
            ZStack {
                // Base gradient
                RoundedRectangle(cornerRadius: 18)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.blue.opacity(0.12),
                                Color.blue.opacity(0.05)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                // Overlay shine
                RoundedRectangle(cornerRadius: 18)
                    .fill(
                        LinearGradient(
                            colors: [.white.opacity(0.1), .clear],
                            startPoint: .top,
                            endPoint: .center
                        )
                    )
            }
            .shadow(color: Color.blue.opacity(0.15), radius: 15, x: 0, y: 8)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.blue.opacity(0.4), Color.blue.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
    }
    
    // MARK: - Helper Functions
    
    
    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .medium
        return formatter
    }()

    private func formattedTime(_ date: Date) -> String {
        Self.timeFormatter.string(from: date)
    }
}
