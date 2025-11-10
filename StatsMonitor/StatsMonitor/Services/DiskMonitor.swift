//
//  DiskMonitor.swift
//  StatsMonitor
//

import Foundation

class DiskMonitor {
    func getDiskUsage() -> DiskStats {
        let fileManager = FileManager.default

        guard let systemAttributes = try? fileManager.attributesOfFileSystem(forPath: "/") else {
            return DiskStats(totalGB: 0, usedGB: 0, freeGB: 0, volumeName: "System")
        }

        let totalSpace = (systemAttributes[.systemSize] as? NSNumber)?.int64Value ?? 0
        let freeSpace = (systemAttributes[.systemFreeSize] as? NSNumber)?.int64Value ?? 0
        let usedSpace = totalSpace - freeSpace

        let totalGB = Double(totalSpace) / ByteSize.GB
        let usedGB = Double(usedSpace) / ByteSize.GB
        let freeGB = Double(freeSpace) / ByteSize.GB

        let volumeName = getVolumeName() ?? "Macintosh HD"

        return DiskStats(
            totalGB: totalGB,
            usedGB: usedGB,
            freeGB: freeGB,
            volumeName: volumeName
        )
    }

    private func getVolumeName() -> String? {
        let fileManager = FileManager.default
        if let volumeURL = fileManager.urls(for: .documentDirectory, in: .localDomainMask).first?.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent() {
            return (try? volumeURL.resourceValues(forKeys: [.volumeNameKey]))?.volumeName
        }
        return nil
    }
}
