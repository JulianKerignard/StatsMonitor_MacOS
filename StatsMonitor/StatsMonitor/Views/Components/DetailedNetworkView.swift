//
//  DetailedNetworkView.swift
//  StatsMonitor
//
//  Detailed network view for menu bar
//

import SwiftUI

struct DetailedNetworkView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: "network")
                    .font(.system(size: 20))
                    .foregroundColor(.blue)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Network")
                        .font(.system(size: 16, weight: .bold))
                    
                    Text("Real-time Bandwidth")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            Divider()
            
            // Upload/Download stats
            VStack(spacing: 12) {
                // Upload
                networkStatRow(
                    icon: "arrow.up.circle.fill",
                    label: "Upload",
                    value: systemMonitor.stats.network.formattedUpload,
                    color: .green
                )
                
                // Download
                networkStatRow(
                    icon: "arrow.down.circle.fill",
                    label: "Download",
                    value: systemMonitor.stats.network.formattedDownload,
                    color: .blue
                )
            }
            
            Divider()

            // Network charts
            VStack(spacing: 12) {
                // Upload chart
                VStack(alignment: .leading, spacing: 4) {
                    Text("Upload History")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.secondary)

                    MiniChartView(
                        data: systemMonitor.uploadHistory.allPoints,
                        color: .green,
                        maxValue: nil
                    )
                }

                // Download chart
                VStack(alignment: .leading, spacing: 4) {
                    Text("Download History")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.secondary)

                    MiniChartView(
                        data: systemMonitor.downloadHistory.allPoints,
                        color: .blue,
                        maxValue: nil
                    )
                }
            }

            Divider()

            // Total transferred
            VStack(alignment: .leading, spacing: 6) {
                Text("Session Total")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.secondary)
                
                HStack {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 9))
                        .foregroundColor(.green)
                    Text(systemMonitor.stats.network.totalBytesSent.formattedBytes())
                        .font(.system(size: 11))

                    Spacer()

                    Image(systemName: "arrow.down")
                        .font(.system(size: 9))
                        .foregroundColor(.blue)
                    Text(systemMonitor.stats.network.totalBytesReceived.formattedBytes())
                        .font(.system(size: 11))
                }
            }
        }
        .padding(.horizontal, 14)
        .frame(maxHeight: .infinity, alignment: .top)
    }
    
    private func networkStatRow(icon: String, label: String, value: String, color: Color) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
                .frame(width: 24)
            
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.primary)
                .frame(minWidth: 80, alignment: .trailing)
        }
    }
    
}
