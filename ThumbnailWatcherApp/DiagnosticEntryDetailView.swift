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

            List(entry.visibleFilePaths.indices, id: \.self) { index in
                fileRow(path: entry.visibleFilePaths[index])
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

      private func fileRow(path: String) -> some View {
          let url = URL(fileURLWithPath: path)
          let exists = FileManager.default.fileExists(atPath: path)

          return HStack {
              Image(nsImage: NSWorkspace.shared.icon(forFile: path))
                  .resizable()
                  .frame(width: 20, height: 20)

              Text(url.lastPathComponent)
                  .lineLimit(1)
                  .truncationMode(.middle)
              
              
              if !exists {
                  Text("Unavailable")
                      .font(.caption)
                      .foregroundStyle(.secondary)
              }

              Spacer()

              Button {
                  NSWorkspace.shared.activateFileViewerSelecting([url])
              } label: {
                  Image(systemName: "magnifyingglass")
              }
              .buttonStyle(.borderless)
              .disabled(!exists)
              .help("Show in Finder")
          }
          .help(path)
      }
}

