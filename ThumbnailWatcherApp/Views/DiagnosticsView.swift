//
//  DiagnosticsView.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import SwiftUI
import SwiftData
struct DiagnosticsView: View {
    var body: some View {
        TabView {
            DetectedFilesView()
                .tabItem{
                    Label("Files", systemImage: "document")
                }
            ProcessHistoryView()
                .tabItem {
                    Label("History", systemImage: "clock")
                }
           
        }
    }
}

#Preview {
    DiagnosticsView()
        .modelContainer(for: DiagnosticEntry.self, inMemory: true)
}
