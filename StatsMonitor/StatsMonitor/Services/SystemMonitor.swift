//
//  SystemMonitor.swift
//  StatsMonitor
//

import Foundation
import Combine

class SystemMonitor: ObservableObject {
    @Published var stats: SystemStats = .placeholder
    @Published var detailedMemory: DetailedMemoryStats = DetailedMemoryStats(
        totalGB: 0, activeGB: 0, wiredGB: 0, compressedGB: 0,
        cachedGB: 0, freeGB: 0, swapUsedGB: 0, swapTotalGB: 0,
        pressureLevel: .normal
    )
    @Published var cpuHistory = HistoricalData()
    @Published var memoryHistory = HistoricalData()
    @Published var diskHistory = HistoricalData()
    @Published var uploadHistory = HistoricalData()
    @Published var downloadHistory = HistoricalData()

    private let cpuMonitor = CPUMonitor()
    private let memoryMonitor = MemoryMonitor()
    private let diskMonitor = DiskMonitor()
    private let networkMonitor = NetworkMonitor()

    // Notification manager for alerts
    let notificationManager = NotificationManager.shared

    private var timer: Timer?
    private var refreshInterval: TimeInterval = 2.0
    private let monitoringQueue = DispatchQueue(label: "com.statsmonitor.monitoring", qos: .userInitiated)
    private var refreshIntervalObserver: AnyCancellable?

    // Throttling: prevent overlapping updates
    private var isUpdating = false

    init() {
        // Load initial refresh interval from settings
        refreshInterval = AppSettings.shared.refreshInterval

        // Observe refresh interval changes
        refreshIntervalObserver = NotificationCenter.default.publisher(for: .refreshIntervalChanged)
            .sink { [weak self] notification in
                if let newInterval = notification.object as? TimeInterval {
                    self?.updateRefreshInterval(newInterval)
                }
            }

        startMonitoring()
    }

    func startMonitoring() {
        updateStats()

        timer = Timer.scheduledTimer(withTimeInterval: refreshInterval, repeats: true) { [weak self] _ in
            self?.updateStats()
        }
    }

    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }
    
    func forceUpdate() {
        updateStats()
    }

    func clearHistory() {
        // Clear all historical data
        cpuHistory = HistoricalData()
        memoryHistory = HistoricalData()
        diskHistory = HistoricalData()
        uploadHistory = HistoricalData()
        downloadHistory = HistoricalData()
    }

    private func updateRefreshInterval(_ newInterval: TimeInterval) {
        refreshInterval = newInterval

        // Restart monitoring with new interval
        stopMonitoring()
        startMonitoring()
    }

    private func updateStats() {
        // Throttling: skip if previous update is still running
        guard !isUpdating else {
            return
        }

        isUpdating = true

        // Perform ALL monitoring on background queue in one batch
        monitoringQueue.async { [weak self] in
            guard let self = self else { return }

            // Collect all data on background thread
            let cpu = self.cpuMonitor.getCPUUsage()
            let memory = self.memoryMonitor.getMemoryUsage()
            let detailedMemory = self.memoryMonitor.getDetailedMemoryUsage()
            let disk = self.diskMonitor.getDiskUsage()
            let network = self.networkMonitor.getNetworkStats()

            // Single main thread update with all data
            DispatchQueue.main.async {
                // Batch all UI updates together
                self.stats = SystemStats(cpu: cpu, memory: memory, disk: disk, network: network)
                self.detailedMemory = detailedMemory

                // Update historical data (fast operations)
                self.cpuHistory.append(cpu.usagePercentage)
                self.memoryHistory.append(memory.usagePercentage)
                self.diskHistory.append(disk.usagePercentage)
                self.uploadHistory.append(network.uploadMBps)
                self.downloadHistory.append(network.downloadMBps)

                // Check for alert conditions (async, non-blocking)
                Task { @MainActor in
                    self.notificationManager.checkAndSendAlerts(
                        cpu: cpu.usagePercentage,
                        memory: memory.usagePercentage,
                        disk: disk.usagePercentage
                    )
                }

                // Reset throttling flag
                self.isUpdating = false
            }
        }
    }

    deinit {
        stopMonitoring()
    }
}
