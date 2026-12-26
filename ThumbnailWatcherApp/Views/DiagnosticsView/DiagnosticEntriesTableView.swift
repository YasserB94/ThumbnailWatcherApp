//
//  DiagnosticEntriesTable.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 25/12/2026.
//

import SwiftUI
import SwiftData

struct DiagnosticEntriesTableView: View {
    @Environment(\.modelContext) private var modelContext
    
    private typealias EntriesByIncidentIdGroups = [UUID?: [DiagnosticEntry]]
    let entries: [DiagnosticEntry]
    
    @Binding var selectedEntryID: DiagnosticEntry.ID?
    
    @State private var entriesSortOrder = [
        KeyPathComparator(\DiagnosticEntry.createdAt, order: .reverse)
    ]
    
    private var entriesByIncidentUUID: EntriesByIncidentIdGroups {
        let sorted = entries.sorted(using: entriesSortOrder)
        return Dictionary(grouping:sorted) { $0.incidentID }
    }
    
    private func sortedIncidentIDs(
        from groups: EntriesByIncidentIdGroups
    )->[UUID?]{
        return groups.keys.sorted { lhs , rhs in
            let lhsDate = groups[lhs]?.map(\.createdAt).max() ?? .distantPast
            let rhsDate = groups[rhs]?.map(\.createdAt).max() ?? .distantPast
            return lhsDate > rhsDate
        }
    }
    
    
    
    var body: some View {
        let groups = self.entriesByIncidentUUID
        let ids = sortedIncidentIDs(from: groups)
        
        Table(of: DiagnosticEntry.self,selection: $selectedEntryID, sortOrder: $entriesSortOrder){
            TableColumn("Date", value: \.createdAt) {entry in
                Text(entry.createdAt.formatted())
            }
            TableColumn("Process", value: \.processName)
            
            TableColumn("Files", value: \.visibleFileCount) { entry in
                Text(String(entry.visibleFileCount))
            }
            
            TableColumn("Excel files", value: \.excelFileCount) { entry in
                Text(String(entry.excelFileCount))
            }
            
            TableColumn("Word files", value: \.wordFileCount) { entry in
                Text(String(entry.wordFileCount))
            }
        } rows :{
            ForEach(ids, id:\.self) { incidentID in
                let group = groups[incidentID] ?? []
                
                Section(self.incidentTitle(incidentID, processCount: group.count)){
                    ForEach(group) {entry in
                        TableRow(entry)
                    }
                }
            }
        }
        .onDeleteCommand {
            do {
                guard let entryId = self.selectedEntryID else { return }
                try self.deleteEntry(id: entryId)
            }catch {
                fatalError("Record deletion failed \(error.localizedDescription)")
            }
        }
        .contextMenu(forSelectionType: DiagnosticEntry.ID.self) { ids in
            if let id = ids.first {
                Button("Delete entry", role: .destructive){
                    do {
                        try self.deleteEntry(id: id)
                    } catch  {
                        fatalError("Record deletion failed \(error.localizedDescription)")
                    }
                    
                }
            }
            
            
        }
    }
    
    private func incidentTitle(_ id: UUID?, processCount: Int) -> String {
        guard let id = id else {
            return "Entries without incident ID"
        }
        return "Incident \(id.uuidString.prefix(8)) - \(processCount) processes"
    }
    
    private func deleteEntry(id: DiagnosticEntry.ID) throws {
        guard let entry = entries.first(where: { $0.id == id }) else {
            return
        }
        if(selectedEntryID == id){
           selectedEntryID = nil
        }
        try entry.delete(ctx: self.modelContext)
    }
}

#Preview {
    DiagnosticEntriesTableView(entries: [], selectedEntryID: .constant(nil))
}
