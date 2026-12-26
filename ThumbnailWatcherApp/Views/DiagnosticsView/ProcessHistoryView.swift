//
//  ProcessHistoryView.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 24/12/2026.
//

import SwiftUI
import SwiftData

struct ProcessHistoryView: View {
    @Query private var entries: [DiagnosticEntry]
    
    
    @State private var selectedEntryID: DiagnosticEntry.ID?
    
    private var selectedEntry:DiagnosticEntry? {
        entries.first { $0.id == self.selectedEntryID }
    }
    
    var body: some View {
        VSplitView {
            DiagnosticEntriesTableView(
                entries: self.entries,
                selectedEntryID: $selectedEntryID
            )
            .frame(maxWidth: .infinity,minHeight: 200, idealHeight: 300, maxHeight: 600)
            .overlay {
                if entries.isEmpty {
                    ContentUnavailableView(
                        "No entries available", systemImage: "checkmark.circle",
                        description: Text("No processes have been terminated")
                    )
                    .frame(alignment: .center)
                }
            }
            VStack{
                if let entry = selectedEntry {
                    DiagnosticEntryDetailView(entry: entry)
                }else {
                    ContentUnavailableView(
                        "No process selected", systemImage: "cursorarrow.click",
                        description: Text("Select a process to inspect")
                    )
                }
            }.frame(maxWidth: .infinity, minHeight: 250, idealHeight: 300, maxHeight: .infinity)
            
        }
    }
}

#Preview {
    ProcessHistoryView()
}
