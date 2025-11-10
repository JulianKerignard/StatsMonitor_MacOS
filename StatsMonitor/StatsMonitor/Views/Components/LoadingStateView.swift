//
//  LoadingStateView.swift
//  StatsMonitor
//
//  Reusable loading and empty state component
//

import SwiftUI

struct LoadingStateView: View {
    let message: String
    let scale: CGFloat
    
    init(message: String = "Loading...", scale: CGFloat = 0.8) {
        self.message = message
        self.scale = scale
    }
    
    var body: some View {
        VStack(spacing: 8) {
            ProgressView()
                .scaleEffect(scale)
            Text(message)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 80, alignment: .center)
    }
}

struct EmptyStateView: View {
    let title: String
    let subtitle: String?
    
    init(title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
            
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.system(size: 9))
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 80, alignment: .center)
    }
}
