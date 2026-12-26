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
}
