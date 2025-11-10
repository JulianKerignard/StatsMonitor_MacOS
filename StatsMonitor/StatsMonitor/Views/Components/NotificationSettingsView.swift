//
//  NotificationSettingsView.swift
//  StatsMonitor
//
//  UI for configuring resource alert notifications
//

import SwiftUI
import UserNotifications

struct NotificationSettingsView: View {
    @ObservedObject var notificationManager = NotificationManager.shared
    @State private var showTestConfirmation = false

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.blue)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Notifications")
                        .font(.system(size: 18, weight: .semibold))

                    Text("Receive alerts when resources are elevated")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }

                Spacer()
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Permission Status
                    permissionSection

                    Divider()

                    // Master Toggle
                    masterToggleSection

                    Divider()

                    // Individual Resource Toggles
                    resourceTogglesSection

                    Divider()

                    // Cooldown Settings
                    cooldownSection

                    Divider()

                    // Sustained Threshold Settings
                    thresholdSection

                    Divider()

                    // Test Button
                    testSection
                }
                .padding()
            }
        }
    }

    // MARK: - Sections

    private var permissionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Permission Status", systemImage: "checkmark.shield.fill")
                .font(.system(size: 14, weight: .semibold))

            HStack {
                statusIndicator

                Spacer()

                if notificationManager.authorizationStatus == .notDetermined {
                    Button("Request Permission") {
                        Task {
                            await notificationManager.requestPermission()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                } else if notificationManager.authorizationStatus == .denied {
                    Button("Open System Preferences") {
                        openSystemPreferences()
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }

    private var statusIndicator: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)

            Text(statusText)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
        }
    }

    private var statusColor: Color {
        switch notificationManager.authorizationStatus {
        case .authorized: return .green
        case .denied: return .red
        case .notDetermined: return .orange
        case .provisional: return .yellow
        case .ephemeral: return .blue
        @unknown default: return .gray
        }
    }

    private var statusText: String {
        switch notificationManager.authorizationStatus {
        case .authorized: return "Authorized - Notifications enabled"
        case .denied: return "Denied - Please enable in System Preferences"
        case .notDetermined: return "Not requested - Click button to request"
        case .provisional: return "Provisional - Limited notifications"
        case .ephemeral: return "Ephemeral - Temporary authorization"
        @unknown default: return "Unknown status"
        }
    }

    private var masterToggleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(isOn: $notificationManager.isEnabled) {
                HStack(spacing: 6) {
                    Image(systemName: notificationManager.isEnabled ? "bell.fill" : "bell.slash.fill")
                        .foregroundColor(notificationManager.isEnabled ? .blue : .secondary)

                    Text("Enable Notifications")
                        .font(.system(size: 14, weight: .semibold))
                }
            }
            .toggleStyle(.switch)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(notificationManager.isEnabled ? Color.blue.opacity(0.1) : Color.clear)
            )
            .disabled(notificationManager.authorizationStatus != .authorized)

            if !notificationManager.isEnabled {
                Text("All resource alerts are disabled")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .padding(.leading, 12)
            }
        }
    }

    private var resourceTogglesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Alert Preferences", systemImage: "slider.horizontal.3")
                .font(.system(size: 14, weight: .semibold))

            VStack(spacing: 8) {
                resourceToggle(
                    isOn: $notificationManager.cpuAlertsEnabled,
                    icon: "cpu.fill",
                    title: "CPU Alerts",
                    description: "Alert when CPU usage is elevated"
                )

                resourceToggle(
                    isOn: $notificationManager.memoryAlertsEnabled,
                    icon: "memorychip.fill",
                    title: "RAM Alerts",
                    description: "Alert when memory usage is elevated"
                )

                resourceToggle(
                    isOn: $notificationManager.diskAlertsEnabled,
                    icon: "internaldrive.fill",
                    title: "Disk Alerts",
                    description: "Alert when disk usage is elevated"
                )
            }
        }
    }

    private func resourceToggle(isOn: Binding<Bool>, icon: String, title: String, description: String) -> some View {
        Toggle(isOn: isOn) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(isOn.wrappedValue ? .blue : .secondary)
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 13, weight: .medium))

                    Text(description)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
            }
        }
        .toggleStyle(.switch)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isOn.wrappedValue ? Color.blue.opacity(0.1) : Color.clear)
        )
        .disabled(!notificationManager.isEnabled || notificationManager.authorizationStatus != .authorized)
    }

    private var cooldownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Cooldown Period", systemImage: "clock.fill")
                .font(.system(size: 14, weight: .semibold))

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Minimum time between alerts")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)

                    Spacer()

                    Text("\(Int(notificationManager.cooldownMinutes)) minutes")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.blue)
                }

                Slider(value: $notificationManager.cooldownMinutes, in: 5...30, step: 1)
                    .disabled(!notificationManager.isEnabled)

                HStack {
                    Text("5 min")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)

                    Spacer()

                    Text("30 min")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
            }
        }
    }

    private var thresholdSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Sustained Threshold", systemImage: "timer")
                .font(.system(size: 14, weight: .semibold))

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Duration before triggering alert")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)

                    Spacer()

                    Text("\(Int(notificationManager.sustainedThresholdSeconds))s")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.blue)
                }

                Slider(value: $notificationManager.sustainedThresholdSeconds, in: 4...60, step: 2)
                    .disabled(!notificationManager.isEnabled)

                HStack {
                    Text("4s")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)

                    Spacer()

                    Text("60s")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }

                Text("Prevents false alarms from brief usage spikes")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
        }
    }

    private var testSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Test Notifications", systemImage: "testtube.2")
                .font(.system(size: 14, weight: .semibold))

            HStack {
                Button(action: {
                    notificationManager.sendTestNotification()
                    showTestConfirmation = true

                    // Hide confirmation after 3 seconds
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        showTestConfirmation = false
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "paperplane.fill")
                        Text("Send Test Notification")
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(notificationManager.authorizationStatus != .authorized)

                Spacer()

                Button(action: {
                    notificationManager.removeAllNotifications()
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "trash")
                        Text("Clear All")
                    }
                }
                .buttonStyle(.bordered)
            }

            if showTestConfirmation {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Test notification sent!")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.green)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("→ Check the top-right corner of your screen")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)

                        Text("→ Or open Notification Center (click clock in menu bar)")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)

                        Text("→ If nothing appears, check System Settings → Notifications → StatsMonitor")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                    }
                    .padding(.leading, 20)
                }
                .padding(10)
                .background(Color.green.opacity(0.1))
                .cornerRadius(8)
                .transition(.opacity)
            }

            HStack {
                Text("Use test notification to verify settings are working")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)

                Spacer()

                Button("Open System Settings") {
                    openNotificationSettings()
                }
                .font(.system(size: 10))
                .buttonStyle(.link)
            }
        }
    }

    // MARK: - Actions

    private func openSystemPreferences() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.notifications") {
            NSWorkspace.shared.open(url)
        }
    }

    private func openNotificationSettings() {
        // Try modern System Settings first (macOS 13+)
        if let url = URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension") {
            NSWorkspace.shared.open(url)
        } else {
            // Fallback to older preferences
            openSystemPreferences()
        }
    }
}

// MARK: - Preview

#Preview {
    NotificationSettingsView()
}
