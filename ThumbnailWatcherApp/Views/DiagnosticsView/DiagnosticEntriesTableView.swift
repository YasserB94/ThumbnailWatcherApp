//
//  DiagnosticEntriesTable.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 25/12/2026.
//

import SwiftUI

struct DiagnosticEntriesTableView: View {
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
            
            TableColumn("Open files", value: \.openFileCount) { entry in
                Text(String(entry.openFileCount))
            }
            
            TableColumn("Visible files", value: \.visibleFileCount) { entry in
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
    }
    
    private func incidentTitle(_ id: UUID?, processCount: Int) -> String {
        guard let id = id else {
            return "Entries without incident ID"
        }
        return "Incident \(id.uuidString.prefix(8)) - \(processCount) processes"
    }
}

#Preview {
    DiagnosticEntriesTableView(entries: [], selectedEntryID: .constant(nil))
}
