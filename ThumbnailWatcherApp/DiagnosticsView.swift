//
//  DiagnosticsView.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import SwiftUI
import SwiftData
struct DiagnosticsView: View {
    @Query(sort: \DiagnosticEntry.createdAt, order: .reverse)
    private var entries: [DiagnosticEntry]

    var body: some View {
        Table(entries) {
            TableColumn("Date") { entry in
                Text(entry.createdAt.formatted())
            }

            TableColumn("PID") { entry in
                Text(String(entry.pid))
            }
            .width(70)

            TableColumn("Process", value: \.processName)

            TableColumn("Open files") { entry in
                Text(String(entry.filePaths.count))
            }

            TableColumn("Excel files") { entry in
                Text(String(entry.excelFiles().count))
            }
            
            TableColumn("Word files") { entry in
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
    }
}

#Preview {
    DiagnosticsView()
        .modelContainer(for: DiagnosticEntry.self, inMemory: true)
}
