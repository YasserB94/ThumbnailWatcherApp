//
//  DiagnosticEntryDetailView.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 24/12/2026.
//

import SwiftUI

struct DiagnosticEntryDetailView: View {
    let entry:DiagnosticEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            processDetails

            Divider()

            Text("Open files (\(entry.visibleFilePaths.count))")
                .font(.headline)

            List(entry.visibleFilePaths.indices, id: \.self) { i in
                DiagnosticEntryDetailFileRowView(path: entry.visibleFilePaths[i])
            }
            .listStyle(.bordered)
        }
        .padding()
    }
    
    private var processDetails: some View {
          Grid(alignment: .leading, horizontalSpacing: 24) {
              GridRow {
                  Text("Process")
                      .foregroundStyle(.secondary)
                  Text(entry.processName)

                  Text("PID")
                      .foregroundStyle(.secondary)
                  Text(String(entry.pid))
              }

              GridRow {
                  Text("Recorded")
                      .foregroundStyle(.secondary)
                  Text(entry.createdAt.formatted())

                  Text("Memory")
                      .foregroundStyle(.secondary)
                  Text(memoryUsage)
              }

              GridRow {
                  Text("User CPU time")
                      .foregroundStyle(.secondary)
                  Text(String(entry.userCPUTime))

                  Text("System CPU time")
                      .foregroundStyle(.secondary)
                  Text(String(entry.systemCPUTime))
              }
          }
          .textSelection(.enabled)
      }
    
      private var memoryUsage: String {
          ByteCountFormatter.string(
              fromByteCount: Int64(clamping: entry.memoryUsage),
              countStyle: .memory
          )
      }
}

