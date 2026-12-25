//
//  DetectedFilesView.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 25/12/2026.
//

import SwiftUI
import SwiftData

struct DetectedFilesView: View {
    @Query private var files: [DetectedFile]
    
    @State private var sortOrder = [
        KeyPathComparator(\DetectedFile.incidentCount, order:.reverse),
        KeyPathComparator(\DetectedFile.occurenceCount, order: .reverse)
    ]
    
    private var sortedFiles: [DetectedFile] {
        self.files.sorted(using: self.sortOrder)
    }
    
    @State private var selectedFileID: DetectedFile.ID?

    
    var body: some View {
        Table(
            sortedFiles,
            selection: $selectedFileID,
            sortOrder: $sortOrder
        ){
            TableColumn("File", value: \.path){ file in
                DiagnosticEntryDetailFileRowView(path: file.path)
            }
            
            TableColumn("Incidents", value: \.incidentCount) {file in
                Text(String(file.incidentCount))
                    .monospacedDigit()
            }
            
            TableColumn("Occurrences", value:\.occurenceCount) {file in
                Text(String(file.occurenceCount))
                    .monospacedDigit()
            }
            
            TableColumn("First seen", sortUsing: KeyPathComparator(\DetectedFile.firstSeen)) { file in
                Text(file.firstSeen?.formatted() ?? "—")
            }

            TableColumn("Last seen", sortUsing: KeyPathComparator(\DetectedFile.lastSeen)) { file in
                Text(file.lastSeen?.formatted() ?? "—")
            }
       
            
        }
        
    }
}

#Preview {
    DetectedFilesView()
}
