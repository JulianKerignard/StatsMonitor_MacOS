//
//  WindowAccessor.swift
//  StatsMonitor
//
//  Utility to access NSWindow from SwiftUI for advanced customization
//

import SwiftUI
import AppKit
import Combine

/// A thread-safe box that holds a weak reference to NSWindow
class WeakWindowBox: ObservableObject {
    weak var window: NSWindow? {
        didSet {
            objectWillChange.send()
        }
    }

    init() {}
}

/// A view that provides access to the NSWindow hosting a SwiftUI view
struct WindowAccessor: NSViewRepresentable {
    @ObservedObject var windowBox: WeakWindowBox

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async { [weak windowBox = self.windowBox] in
            windowBox?.window = view.window
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async { [weak windowBox = self.windowBox] in
            windowBox?.window = nsView.window
        }
    }
}

/// Extension to easily access window from any SwiftUI View
extension View {
    /// Provides access to the NSWindow hosting this view
    func accessWindow(_ windowBox: WeakWindowBox) -> some View {
        self.background(WindowAccessor(windowBox: windowBox))
    }
}

/// Window configurator for dashboard-style windows
struct DashboardWindowConfigurator: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            if let window = view.window {
                configureDashboardWindow(window)
            }
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        if let window = nsView.window {
            configureDashboardWindow(window)
        }
    }

    private func configureDashboardWindow(_ window: NSWindow) {
        // Professional dashboard window configuration
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden

        // Smooth animations
        window.animationBehavior = .documentWindow

        // Allow window to be moved by dragging background
        window.isMovableByWindowBackground = true

        // Optional: Make window float above other windows (uncomment if needed)
        // window.level = .floating

        // Optional: Always show close/minimize buttons in modern style
        window.standardWindowButton(.closeButton)?.isHidden = false
        window.standardWindowButton(.miniaturizeButton)?.isHidden = false
        window.standardWindowButton(.zoomButton)?.isHidden = true // Hide maximize
    }
}

/// Extension to apply dashboard window configuration
extension View {
    func configureDashboardWindow() -> some View {
        self.background(DashboardWindowConfigurator())
    }
}
