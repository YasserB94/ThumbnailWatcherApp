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
    
    private var groupedEntries: [UUID?: [DiagnosticEntry]] {
        let sorted = entries.sorted(using: sortOrder)

        return Dictionary(grouping: sorted) { entry in
            entry.incidentID
        }
    }
    private var sortedIncidentIDs: [UUID?] {
        let groups = groupedEntries

        return groups.keys.sorted { lhs, rhs in
            let leftDate = groups[lhs]?.map(\.createdAt).max() ?? .distantPast
            let rightDate = groups[rhs]?.map(\.createdAt).max() ?? .distantPast

            return leftDate > rightDate
        }
    }
    
    @State private var selectedID: DiagnosticEntry.ID?
    
    private var selectedEntry:DiagnosticEntry? {
        entries.first(where:{$0.id == self.selectedID})
    }
    private func incidentTitle(_ id: UUID?, count: Int) -> String {
        guard let id else {
            return "Historical entries without incident ID"
        }

        let shortID = id.uuidString.prefix(8)

        return "Incident \(shortID) · \(count) processes"
    }
    
    var body: some View {
        VSplitView {
            Table(
                of: DiagnosticEntry.self,
                selection: $selectedID,
                sortOrder: $sortOrder
            ) {
                TableColumn("Date", value: \.createdAt) { entry in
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

            } rows: {
                ForEach(sortedIncidentIDs, id: \.self) { incidentID in
                    let group = groupedEntries[incidentID] ?? []

                    Section(incidentTitle(incidentID, count: group.count)) {
                        ForEach(group) { entry in
                            TableRow(entry)
                        }
                    }
                }
            }            .overlay {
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
