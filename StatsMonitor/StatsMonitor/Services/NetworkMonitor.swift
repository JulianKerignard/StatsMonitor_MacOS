//
//  NetworkMonitor.swift
//  StatsMonitor
//
//  Monitor network bandwidth usage
//

import Foundation
import SystemConfiguration

struct NetworkStats {
    let uploadBytesPerSecond: Double
    let downloadBytesPerSecond: Double
    let totalBytesSent: UInt64
    let totalBytesReceived: UInt64
    
    var uploadMBps: Double {
        uploadBytesPerSecond / 1_048_576
    }
    
    var downloadMBps: Double {
        downloadBytesPerSecond / 1_048_576
    }
    
    var formattedUpload: String {
        uploadBytesPerSecond.formattedBytesPerSecond()
    }

    var formattedDownload: String {
        downloadBytesPerSecond.formattedBytesPerSecond()
    }

    
    static let zero = NetworkStats(
        uploadBytesPerSecond: 0,
        downloadBytesPerSecond: 0,
        totalBytesSent: 0,
        totalBytesReceived: 0
    )
}

class NetworkMonitor {
    private var lastBytesSent: UInt64 = 0
    private var lastBytesReceived: UInt64 = 0
    private var lastTimestamp: Date?
    
    func getNetworkStats() -> NetworkStats {
        let (totalSent, totalReceived) = getTotalBytes()
        let currentTime = Date()
        
        var uploadRate: Double = 0
        var downloadRate: Double = 0
        
        if let lastTime = lastTimestamp {
            let timeDelta = currentTime.timeIntervalSince(lastTime)
            if timeDelta > 0 {
                // Handle counter reset (network change, system reboot, etc.)
                // If current value is less than previous, counters were reset
                if totalSent >= lastBytesSent && totalReceived >= lastBytesReceived {
                    let bytesSentDelta = Double(totalSent - lastBytesSent)
                    let bytesReceivedDelta = Double(totalReceived - lastBytesReceived)
                    
                    uploadRate = bytesSentDelta / timeDelta
                    downloadRate = bytesReceivedDelta / timeDelta
                } else {
                    // Counter reset detected - use current values as delta
                    uploadRate = Double(totalSent) / timeDelta
                    downloadRate = Double(totalReceived) / timeDelta
                }
            }
        }
        
        lastBytesSent = totalSent
        lastBytesReceived = totalReceived
        lastTimestamp = currentTime
        
        return NetworkStats(
            uploadBytesPerSecond: uploadRate,
            downloadBytesPerSecond: downloadRate,
            totalBytesSent: totalSent,
            totalBytesReceived: totalReceived
        )
    }
    
    private func getTotalBytes() -> (sent: UInt64, received: UInt64) {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        var totalSent: UInt64 = 0
        var totalReceived: UInt64 = 0
        
        guard getifaddrs(&ifaddr) == 0 else {
            return (0, 0)
        }
        
        defer { freeifaddrs(ifaddr) }
        
        var ptr = ifaddr
        while ptr != nil {
            defer { ptr = ptr?.pointee.ifa_next }
            
            guard let interface = ptr?.pointee else { continue }
            let name = String(cString: interface.ifa_name)
            
            // Skip loopback and non-network interfaces
            if name == "lo0" || name.hasPrefix("utun") || name.hasPrefix("awdl") {
                continue
            }
            
            // Only process AF_LINK (link layer) addresses
            if interface.ifa_addr.pointee.sa_family == UInt8(AF_LINK) {
                // Safety check: ensure ifa_data is not nil before casting
                // The guard let protects against null pointer dereferencing
                // The AF_LINK family check ensures we're reading the correct structure type
                guard let ifaData = interface.ifa_data else {
                    continue
                }

                // Safe cast: ifaData is guaranteed to be if_data* for AF_LINK family
                let data = unsafeBitCast(ifaData, to: UnsafeMutablePointer<if_data>.self)

                totalSent += UInt64(data.pointee.ifi_obytes)
                totalReceived += UInt64(data.pointee.ifi_ibytes)
            }
        }
        
        return (totalSent, totalReceived)
    }
}
