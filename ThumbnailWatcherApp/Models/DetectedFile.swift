//
//  DetectedFile.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 24/12/2026.
//

import Foundation
import SwiftData

@Model
final class DetectedFile {
    @Attribute(.unique)
    var path: String
    
    var fileName: String {
        URL(filePath: self.path).lastPathComponent
    }
    
    var entries: [DiagnosticEntry] = []
   
    /// The total amount of processes this file was spotted in during a termination incident
    var occurenceCount:Int {
        entries.count
    }
    
    /// The total amoutn of times this file was present in a termination incident
    var incidentCount: Int {
        let incidentIDs = entries.compactMap(\.incidentID)
        return Set(incidentIDs).count
    }
    
    var firstSeen: Date? {
        entries.map(\.createdAt).min()
    }
    
    var lastSeen: Date? {
        entries.map(\.createdAt).max()
    }
    
    init(path: String){
        self.path = path
    }
   
    /// Get the first match based on file path or insert intoi ctx.  Context is not saved
    static func firstOrInsert(
        path: String,
        context: ModelContext
    ) throws -> DetectedFile {
        let predicate = #Predicate<DetectedFile> { file in
            file.path == path
        }

        var descriptor = FetchDescriptor(predicate: predicate)
        descriptor.fetchLimit = 1
        
        guard let existing = try context.fetch(descriptor).first else {
            // Does not exist -> create + insert
            let file = DetectedFile(path: path)
            context.insert(file)
            return file
        }
        return existing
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
