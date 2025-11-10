//
//  AppIconView.swift
//  StatsMonitor
//
//  Reusable app icon component with fallback
//

import SwiftUI
import AppKit

struct AppIconView: View {
    let icon: NSImage?
    let size: CGFloat
    let cornerRadius: CGFloat
    
    init(
        icon: NSImage?,
        size: CGFloat = 20,
        cornerRadius: CGFloat = 4
    ) {
        self.icon = icon
        self.size = size
        self.cornerRadius = cornerRadius
    }
    
    var body: some View {
        Group {
            if let icon = icon {
                Image(nsImage: icon)
                    .resizable()
                    .frame(width: size, height: size)
                    .cornerRadius(cornerRadius)
            } else {
                Image(systemName: "app.fill")
                    .font(.system(size: size * 0.8))
                    .foregroundColor(.gray)
                    .frame(width: size, height: size)
            }
        }
    }
}
