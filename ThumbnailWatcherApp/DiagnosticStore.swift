//
//  DiagnosticStore.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 26/12/2026.
//

import Foundation
import SwiftData
import ThumbnailWatch

struct DiagnosticStore {
    private init(){}
   
    nonisolated static func saveIncident(
        incidentID: UUID,
        processes: [TerminatedProcess],
        container: ModelContainer
    ) throws {
        let ctx = ModelContext(container)
        
        for p in processes {
            let entry = DiagnosticEntry(
                incidentID: incidentID, process: p.info, filePaths: p.filePaths
            )
            ctx.insert(entry)
            
            for path in Set(entry.visibleFilePaths){
                let file = try DetectedFile.firstOrInsert(path: path, context: ctx)
                entry.detectedFiles.append(file)
            }
        }
       // Persist incident
        try ctx.save()
    }
    
    /// Removes expired diagnostics and orphaned file records.
    nonisolated static func cleanup(
        container: ModelContainer,
        retentionDays: Int = 30
    ) throws {
        guard retentionDays > 0 else { return }

        let ctx = ModelContext(container)
        let calendar = Calendar.current

        guard let cutoff = calendar.date(byAdding: .day,value: -retentionDays, to: .now
        ) else {
            return
        }

        let predicate = #Predicate<DiagnosticEntry> { entry in
            entry.createdAt < cutoff
        }
        let descriptor = FetchDescriptor(predicate: predicate)
        let expiredEntries = try ctx.fetch(descriptor)

        // Remove relationships and expired entries.
        for entry in expiredEntries {
            entry.detectedFiles.removeAll()
            ctx.delete(entry)
        }

        // Remove files that have no remaining diagnostic entries.
        let files = try ctx.fetch(FetchDescriptor<DetectedFile>())

        for file in files where file.entries.isEmpty {
            ctx.delete(file)
        }

        try ctx.save()
    }
}
