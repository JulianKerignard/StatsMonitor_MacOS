//
//  AppIconGenerator.swift
//  StatsMonitor
//
//  Generate app icon programmatically
//

import SwiftUI
import AppKit

/// Generates a custom app icon for StatsMonitor
struct AppIconGenerator {
    
    /// Generate the main app icon with stats theme
    static func generateIcon(size: CGSize = CGSize(width: 1024, height: 1024)) -> NSImage {
        let image = NSImage(size: size)
        
        image.lockFocus()
        
        // Background gradient (blue to dark blue)
        let gradient = NSGradient(colors: [
            NSColor(red: 0.2, green: 0.5, blue: 0.9, alpha: 1.0),
            NSColor(red: 0.1, green: 0.3, blue: 0.7, alpha: 1.0)
        ])
        gradient?.draw(in: NSRect(origin: .zero, size: size), angle: 135)
        
        // Add rounded rectangle overlay for depth
        let overlayRect = NSRect(
            x: size.width * 0.15,
            y: size.height * 0.15,
            width: size.width * 0.7,
            height: size.height * 0.7
        )
        let overlayPath = NSBezierPath(roundedRect: overlayRect, xRadius: 60, yRadius: 60)
        NSColor(white: 1.0, alpha: 0.1).setFill()
        overlayPath.fill()
        
        // Draw chart lines (CPU, Memory, Disk visualization)
        drawChartLines(in: size)
        
        // Draw bars at the bottom
        drawStatBars(in: size)
        
        image.unlockFocus()
        
        return image
    }
    
    private static func drawChartLines(in size: CGSize) {
        let margin: CGFloat = size.width * 0.2
        let chartHeight: CGFloat = size.height * 0.35
        let chartWidth: CGFloat = size.width - (margin * 2)
        let baseY: CGFloat = size.height * 0.55
        
        // Line path with curved segments
        let linePath = NSBezierPath()
        
        // Start point
        linePath.move(to: NSPoint(x: margin, y: baseY))
        
        // Create a smooth wave
        linePath.curve(
            to: NSPoint(x: margin + chartWidth * 0.33, y: baseY - chartHeight * 0.4),
            controlPoint1: NSPoint(x: margin + chartWidth * 0.1, y: baseY - chartHeight * 0.1),
            controlPoint2: NSPoint(x: margin + chartWidth * 0.23, y: baseY - chartHeight * 0.5)
        )
        
        linePath.curve(
            to: NSPoint(x: margin + chartWidth * 0.66, y: baseY - chartHeight * 0.6),
            controlPoint1: NSPoint(x: margin + chartWidth * 0.43, y: baseY - chartHeight * 0.3),
            controlPoint2: NSPoint(x: margin + chartWidth * 0.56, y: baseY - chartHeight * 0.7)
        )
        
        linePath.curve(
            to: NSPoint(x: margin + chartWidth, y: baseY - chartHeight * 0.3),
            controlPoint1: NSPoint(x: margin + chartWidth * 0.76, y: baseY - chartHeight * 0.5),
            controlPoint2: NSPoint(x: margin + chartWidth * 0.9, y: baseY - chartHeight * 0.2)
        )
        
        linePath.lineWidth = size.width * 0.035
        linePath.lineCapStyle = .round
        linePath.lineJoinStyle = .round
        NSColor.white.withAlphaComponent(0.9).setStroke()
        linePath.stroke()
        
        // Add dots on the line
        let dotRadius: CGFloat = size.width * 0.025
        let dotPositions = [
            NSPoint(x: margin, y: baseY),
            NSPoint(x: margin + chartWidth * 0.33, y: baseY - chartHeight * 0.4),
            NSPoint(x: margin + chartWidth * 0.66, y: baseY - chartHeight * 0.6),
            NSPoint(x: margin + chartWidth, y: baseY - chartHeight * 0.3)
        ]
        
        for position in dotPositions {
            let dotRect = NSRect(
                x: position.x - dotRadius,
                y: position.y - dotRadius,
                width: dotRadius * 2,
                height: dotRadius * 2
            )
            let dotPath = NSBezierPath(ovalIn: dotRect)
            NSColor.white.setFill()
            dotPath.fill()
        }
    }
    
    private static func drawStatBars(in size: CGSize) {
        let barWidth: CGFloat = size.width * 0.08
        let barSpacing: CGFloat = size.width * 0.06
        let maxBarHeight: CGFloat = size.height * 0.15
        let baseY: CGFloat = size.height * 0.18
        
        let totalWidth = (barWidth * 3) + (barSpacing * 2)
        let startX = (size.width - totalWidth) / 2
        
        let barHeights: [CGFloat] = [0.7, 0.85, 0.5] // CPU, Memory, Disk
        let barColors = [
            NSColor(red: 0.3, green: 0.8, blue: 0.4, alpha: 1.0), // Green
            NSColor(red: 1.0, green: 0.8, blue: 0.0, alpha: 1.0), // Yellow
            NSColor(red: 0.9, green: 0.4, blue: 0.3, alpha: 1.0)  // Orange
        ]
        
        for i in 0..<3 {
            let x = startX + (CGFloat(i) * (barWidth + barSpacing))
            let height = maxBarHeight * barHeights[i]
            let barRect = NSRect(x: x, y: baseY, width: barWidth, height: height)
            let barPath = NSBezierPath(roundedRect: barRect, xRadius: barWidth * 0.2, yRadius: barWidth * 0.2)
            
            barColors[i].setFill()
            barPath.fill()
            
            // Add highlight
            NSColor.white.withAlphaComponent(0.3).setFill()
            let highlightRect = NSRect(x: x, y: baseY + height * 0.7, width: barWidth, height: height * 0.3)
            let highlightPath = NSBezierPath(roundedRect: highlightRect, xRadius: barWidth * 0.2, yRadius: barWidth * 0.2)
            highlightPath.fill()
        }
    }
    
    /// Save icon to desktop for testing
    static func saveIconToDesktop() {
        let icon = generateIcon()
        
        guard let tiffData = icon.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData),
              let pngData = bitmap.representation(using: .png, properties: [:]) else {
            print("❌ Failed to generate PNG data")
            return
        }

        guard let desktopURL = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first else {
            print("❌ Desktop directory not accessible")
            return
        }
        let fileURL = desktopURL.appendingPathComponent("StatsMonitor_Icon_1024.png")
        
        do {
            try pngData.write(to: fileURL)
            print("✅ Icon saved to: \(fileURL.path)")
            print("📁 Drag this file into Assets.xcassets → AppIcon → 1024x1024 slot")
        } catch {
            print("❌ Error saving icon: \(error)")
        }
    }
    
    /// Generate all required sizes
    static func generateAllSizes() -> [Int: NSImage] {
        let sizes = [16, 32, 64, 128, 256, 512, 1024]
        var icons: [Int: NSImage] = [:]
        
        for size in sizes {
            let cgSize = CGSize(width: size, height: size)
            icons[size] = generateIcon(size: cgSize)
        }
        
        return icons
    }
    
    /// Save all icon sizes to desktop in a folder
    static func saveAllIconSizes() {
        guard let desktopURL = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first else {
            print("❌ Desktop directory not accessible")
            return
        }
        let folderURL = desktopURL.appendingPathComponent("StatsMonitor_Icons")
        
        do {
            try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)
            
            let icons = generateAllSizes()
            
            for (size, icon) in icons {
                guard let tiffData = icon.tiffRepresentation,
                      let bitmap = NSBitmapImageRep(data: tiffData),
                      let pngData = bitmap.representation(using: .png, properties: [:]) else {
                    continue
                }
                
                let filename = "icon_\(size)x\(size).png"
                let fileURL = folderURL.appendingPathComponent(filename)
                try pngData.write(to: fileURL)
                print("✅ Saved: \(filename)")
            }
            
            print("🎉 All icons saved to: \(folderURL.path)")
            NSWorkspace.shared.open(folderURL)
            
        } catch {
            print("❌ Error: \(error)")
        }
    }
}

// MARK: - Preview Helper
#if DEBUG
extension AppIconGenerator {
    static func preview() -> NSImage {
        generateIcon(size: CGSize(width: 256, height: 256))
    }
}
#endif
