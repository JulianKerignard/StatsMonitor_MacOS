//
//  ProgressBarView.swift
//  StatsMonitor
//

import SwiftUI

struct ProgressBarView: View {
    let percentage: Double
    let color: Color?
    let height: CGFloat
    let cornerRadius: CGFloat
    let animated: Bool
    
    // Modern initializer with explicit color
    init(
        percentage: Double,
        color: Color,
        height: CGFloat = 8,
        cornerRadius: CGFloat = 4,
        animated: Bool = false
    ) {
        self.percentage = percentage
        self.color = color
        self.height = height
        self.cornerRadius = cornerRadius
        self.animated = animated
    }
    
    // Legacy initializer with LoadLevel (for backward compatibility)
    init(
        percentage: Double,
        loadLevel: LoadLevel,
        height: CGFloat = 6
    ) {
        self.percentage = percentage
        self.color = nil  // Will use loadLevel color
        self.height = height
        self.cornerRadius = height / 2
        self.animated = true
        self._loadLevel = State(initialValue: loadLevel)
    }
    
    @State private var loadLevel: LoadLevel = .low
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: height)
                
                // Foreground fill
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(effectiveColor)
                    .frame(
                        width: geometry.size.width * CGFloat(min(max(percentage, 0), 100) / 100),
                        height: height
                    )
                    .animation(animated ? .easeInOut(duration: 0.3) : nil, value: percentage)
            }
        }
        .frame(height: height)
    }
    
    private var effectiveColor: Color {
        if let color = color {
            return color
        }
        
        // Fallback to loadLevel color
        return colorForLevel(loadLevel)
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
