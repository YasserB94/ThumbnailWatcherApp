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
            ProcessHistoryView()
                .tabItem {
                    Label("History", systemImage: "clock")
                }
            Text("Hello Tabs")
                .tabItem{
                    Label("Other Tab", systemImage: "todo")
                }
        }
    }
}

#Preview {
    DiagnosticsView()
        .modelContainer(for: DiagnosticEntry.self, inMemory: true)
}
