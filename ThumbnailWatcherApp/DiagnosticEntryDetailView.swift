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
        Text("\(entry.pid) | \(entry.processName)")
    }
}

