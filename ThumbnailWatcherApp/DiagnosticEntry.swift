//
//  DiagnosticEntry.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import Foundation
import SwiftData
import ThumbnailWatch

@Model
final class DiagnosticEntry {
    static let excelExtensions: Set<String> = [
            "xls", "xlsx", "xlsm", "xlsb",
            "xlt", "xltx", "xltm", "xlam"
    ]
    
    var timestamp: Date
    var pid: Int32
    var processName: String
    var filePaths: [String]
    var memoryUsage: UInt64
    var userCPUTime: UInt64
    var systemCPUTime: UInt64

    init(process: ThumbnailWatch.ProcessInfo, filePaths: [String]) {
        self.timestamp = .now
        self.pid = process.pid
        self.processName = process.name
        self.filePaths = filePaths
        self.memoryUsage = process.memUsage
        self.userCPUTime = process.userCPUTime
        self.systemCPUTime = process.sysCPUTime
    }
    
    func excelFiles() -> [String] {
        return filePaths.filter { path in
            let url = URL(fileURLWithPath: path)
            
            guard !url.lastPathComponent.hasPrefix("~$") else {
                  return false
            }
            
            let fileExtension = url.pathExtension.lowercased()
            
            return Self.excelExtensions.contains(fileExtension)
        }
    }
}
