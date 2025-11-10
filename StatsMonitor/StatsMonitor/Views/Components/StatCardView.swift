//
//  StatCardView.swift
//  StatsMonitor
//

import SwiftUI

struct StatCardView: View {
    let icon: String
    let title: String
    let value: String
    let percentage: Double
    let loadLevel: LoadLevel

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(colorForLevel(loadLevel))
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)

                Text(value)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.primary)

                ProgressBarView(percentage: percentage, loadLevel: loadLevel)
            }

            Spacer()

            Text(String(format: "%.0f%%", percentage))
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(colorForLevel(loadLevel))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(colorForLevel(loadLevel).opacity(0.15))
                .cornerRadius(6)
        }
        .padding(.vertical, 8)
    }

    private func colorForLevel(_ level: LoadLevel) -> Color {
        switch level {
        case .low:
            return .green
        case .medium:
            return .orange
        case .high:
            return .red
        }
    }
}
