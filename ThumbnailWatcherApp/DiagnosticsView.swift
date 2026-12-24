//
//  DiagnosticsView.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import SwiftUI
import SwiftData
struct DiagnosticsView: View {
    @Query private var entries: [DiagnosticEntry]
    
    @State private var sortOrder = [
        KeyPathComparator(\DiagnosticEntry.createdAt, order: .reverse)
    ]
    private var sortedEntries: [DiagnosticEntry] {
        entries.sorted(using: sortOrder)
    }
    
    @State private var selectedID: DiagnosticEntry.ID?
    
    private var selectedEntry:DiagnosticEntry? {
        entries.first(where:{$0.id == self.selectedID})
    }
    
    var body: some View {
        VSplitView {
            Table(sortedEntries, selection: $selectedID, sortOrder: $sortOrder) {
                TableColumn("Date", value: \.createdAt) { entry in
                    Text(entry.createdAt.formatted())
                }
                TableColumn("Process", value: \.processName)
                TableColumn("Open files", value:\.openFileCount) { entry in
                    Text(String(entry.filePaths.count))
                }
                TableColumn("Visible files", value:\.visibleFileCount) { entry in
                    Text(String(entry.visibleFileCount))
                }

                TableColumn("Excel files", value: \.excelFileCount) { entry in
                    Text(String(entry.excelFiles().count))
                }
                TableColumn("Word files", value: \.wordFileCount) { entry in
                    Text(String(entry.wordFiles().count))
                }
            }
            .overlay {
                if entries.isEmpty {
                    ContentUnavailableView(
                        "No diagnostics yet",
                        systemImage: "checkmark.circle",
                        description: Text("No termination attempts have been recorded.")
                    )
                }
            }
            .frame(minHeight: 200)
            VStack {
                if let entry = selectedEntry {
                    DiagnosticEntryDetailView(entry: entry)
                } else {
                    ContentUnavailableView(
                        "Selected Process",
                        systemImage: "cursorarrow.click",
                        description: Text("Select a process to inspect.")
                    )
                }
            }
            .frame(maxWidth: .infinity, minHeight: 200, maxHeight: .infinity)
        }
    }
}

#Preview {
    DiagnosticsView()
        .modelContainer(for: DiagnosticEntry.self, inMemory: true)
}
