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
    /// ManyToMany Self<->DetectedFile
    @Relationship(deleteRule: .nullify, inverse: \DetectedFile.entries)
    var detectedFiles: [DetectedFile] = []
    
    static let excelExtensions: Set<String> = [
            "xls", "xlsx", "xlsm", "xlsb",
            "xlt", "xltx", "xltm", "xlam"
    ]
    static let wordExtensions: Set<String> = [
        "doc", "docx", "docm",
        "dot", "dotx", "dotm"
    ]
    
    @Attribute(originalName: "timestamp")
    var createdAt: Date
    var pid: Int32
    var processName: String
    var filePaths: [String]
    var memoryUsage: UInt64
    var userCPUTime: UInt64
    var systemCPUTime: UInt64
    var incidentID: UUID?

    init(incidentID: UUID,process: ThumbnailWatch.ProcessInfo, filePaths: [String]) {
        self.createdAt = .now
        self.pid = process.pid
        self.processName = process.name
        self.filePaths = filePaths
        self.memoryUsage = process.memUsage
        self.userCPUTime = process.userCPUTime
        self.systemCPUTime = process.sysCPUTime
        self.incidentID = incidentID
    }
   
    /// Exclude things like /dev/tty222
    var visibleFilePaths: [String] {
        
        filePaths.filter { path in
            !path.hasPrefix("/dev/")
        }
    }
    
    var visibleFileCount: Int {
        return visibleFilePaths.count
    }
    
    var openFileCount: Int {
        filePaths.count
    }

    var excelFileCount: Int {
        excelFiles().count
    }

    var wordFileCount: Int {
        wordFiles().count
    }
    
    func excelFiles() -> [String] {
        return self.officeFiles(matching: Self.excelExtensions)
    }
    
    func wordFiles() -> [String]{
        return self.officeFiles(matching: Self.wordExtensions)
    }
    
    private func officeFiles(matching extensions: Set<String>) -> [String] {
        return filePaths.filter { path in
            let url = URL(fileURLWithPath: path)

            // Office lock files
            guard !url.lastPathComponent.hasPrefix("~$") else {
                return false
            }

            let fileExtension = url.pathExtension.lowercased()

            return extensions.contains(fileExtension)
        }
    }
    
    /// delete this record from the given context
    func delete(ctx:ModelContext) throws {
        do {
            ctx.delete(self)
            try ctx.save()
        }catch {
            ctx.rollback()
            throw error
        }
    }
}
