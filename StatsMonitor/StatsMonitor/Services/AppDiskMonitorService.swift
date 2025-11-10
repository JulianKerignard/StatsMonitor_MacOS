//
//  AppDiskMonitorService.swift
//  StatsMonitor
//
//  Shared service for application disk usage monitoring
//  Ensures cache is shared across all views
//

import Foundation
import SwiftUI
import Combine

@MainActor
class AppDiskMonitorService: ObservableObject {
    static let shared = AppDiskMonitorService()

    @Published var topApps: [AppDiskUsage] = []
    @Published var isLoading = false

    private let appDiskMonitor = AppDiskMonitor()

    private init() {
        // Private init for singleton
    }

    func loadTopApps(limit: Int = 10) {
        isLoading = true

        Task {
            let apps = await appDiskMonitor.getTopApps(limit: limit)
            await MainActor.run {
                self.topApps = apps
                self.isLoading = false
            }
        }
    }

    func refreshCache() async {
        await appDiskMonitor.refreshCache()
    }
}
