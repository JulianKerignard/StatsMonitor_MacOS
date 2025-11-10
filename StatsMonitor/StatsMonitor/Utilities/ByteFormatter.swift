//
//  ByteFormatter.swift
//  StatsMonitor
//
//  Utility for formatting byte values in human-readable format
//

import Foundation

/// Constants for byte size conversions
enum ByteSize {
    static let KB: Double = 1_024
    static let MB: Double = 1_048_576
    static let GB: Double = 1_073_741_824
    static let TB: Double = 1_099_511_627_776
}

/// Extension for formatting UInt64 byte values
extension UInt64 {
    /// Formats bytes as human-readable string (KB, MB, GB, TB)
    func formattedBytes() -> String {
        let value = Double(self)

        if value >= ByteSize.TB {
            return String(format: "%.2f TB", value / ByteSize.TB)
        } else if value >= ByteSize.GB {
            return String(format: "%.2f GB", value / ByteSize.GB)
        } else if value >= ByteSize.MB {
            return String(format: "%.1f MB", value / ByteSize.MB)
        } else if value >= ByteSize.KB {
            return String(format: "%.0f KB", value / ByteSize.KB)
        } else {
            return String(format: "%.0f B", value)
        }
    }
}

/// Extension for formatting Double byte values (useful for rates like bytes/sec)
extension Double {
    /// Formats bytes per second as human-readable string
    func formattedBytesPerSecond() -> String {
        if self < ByteSize.KB {
            return String(format: "%.0f B/s", self)
        } else if self < ByteSize.MB {
            return String(format: "%.1f KB/s", self / ByteSize.KB)
        } else if self < ByteSize.GB {
            return String(format: "%.2f MB/s", self / ByteSize.MB)
        } else {
            return String(format: "%.2f GB/s", self / ByteSize.GB)
        }
    }

    /// Formats bytes as human-readable string (same logic as UInt64)
    func formattedBytes() -> String {
        if self >= ByteSize.TB {
            return String(format: "%.2f TB", self / ByteSize.TB)
        } else if self >= ByteSize.GB {
            return String(format: "%.2f GB", self / ByteSize.GB)
        } else if self >= ByteSize.MB {
            return String(format: "%.1f MB", self / ByteSize.MB)
        } else if self >= ByteSize.KB {
            return String(format: "%.0f KB", self / ByteSize.KB)
        } else {
            return String(format: "%.0f B", self)
        }
    }
}
