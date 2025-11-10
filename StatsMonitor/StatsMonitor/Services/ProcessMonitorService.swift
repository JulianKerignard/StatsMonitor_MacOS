//
//  ProcessMonitorService.swift
//  StatsMonitor
//
//  Shared service for process monitoring
//

import Foundation
import Combine
import SwiftUI

@MainActor
class ProcessMonitorService: ObservableObject {
    static let shared = ProcessMonitorService()
    
    @Published var topProcesses: [AppProcess] = []
    @Published var isLoading = false
    
    private let processMonitor = ProcessMonitor()
    private var updateTask: Task<Void, Never>?
    
    private init() {
        // Don't start monitoring automatically
        // Will be started when DetailedCPUView appears
    }

    deinit {
        // Ensure task is cancelled when service is deallocated
        updateTask?.cancel()
    }

    func startMonitoring() {
        // Don't restart if already running
        guard updateTask == nil || updateTask?.isCancelled == true else { return }

        updateTask = Task { [weak self] in
            guard let self = self else { return }

            // Initial load
            await self.loadProcesses()

            // Periodic updates every 5 seconds
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(5))
                if !Task.isCancelled {
                    await self.loadProcesses()
                }
            }
        }
    }
    
    func stopMonitoring() {
        updateTask?.cancel()
    }
    
    private func loadProcesses() async {
        isLoading = true
        // Actor isolation ensures thread-safe access to process data
        let processes = await processMonitor.getTopProcesses(sortBy: .cpu, limit: 5)
        self.topProcesses = processes
        self.isLoading = false
    }
}
