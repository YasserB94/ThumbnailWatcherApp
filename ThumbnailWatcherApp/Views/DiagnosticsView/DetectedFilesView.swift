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
    @Environment(\.modelContext) private var modelContext
    
    @State private var sortOrder = [
        KeyPathComparator(\DetectedFile.incidentCount, order:.reverse),
        KeyPathComparator(\DetectedFile.occurenceCount, order: .reverse)
    ]
    
    private var sortedFiles: [DetectedFile] {
        self.filteredFiles.sorted(using: self.sortOrder)
    }
    
    @State private var selectedFileID: DetectedFile.ID?
    
    private enum FileFilter: String, CaseIterable {
        case all = "All files"
        case office = "Office"
        case excel = "Excel"
        case word = "Word"
        case pdf = "PDF"
    }
    @State private var selectedFilter: FileFilter = .office
    
    private var filteredFiles: [DetectedFile] {
        guard selectedFilter != .all else {
            return files
        }
        
        return files.filter { file in
            let url = URL(fileURLWithPath: file.path)
            let fileExtension = url.pathExtension.lowercased()
            
            guard !file.fileName.hasPrefix("~$") else {
                return false
            }
            
            let isExcel = DiagnosticEntry.excelExtensions.contains(fileExtension)
            let isWord = DiagnosticEntry.wordExtensions.contains(fileExtension)
            
            switch selectedFilter {
            case .all:
                return true
            case .office:
                return isExcel || isWord
            case .excel:
                return isExcel
            case .word:
                return isWord
            case .pdf:
                return fileExtension == "pdf"
            }
        }
    }
    
    var body: some View {
        VStack{
            Picker("File type", selection: $selectedFilter) {
                ForEach(FileFilter.allCases, id: \.self) { filter in
                    Text(filter.rawValue)
                        .tag(filter)
                }
            }
            .padding()
            .pickerStyle(.segmented)
            .labelsHidden()
            .onChange(of: selectedFilter) {
                selectedFileID = nil
            }
            Table(
                sortedFiles,
                selection: $selectedFileID,
                sortOrder: $sortOrder
            ){
                TableColumn("File", value: \.path){ file in
                    FileRowView(path: file.path)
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
            .onDeleteCommand {
                do {
                    guard let fileId = self.selectedFileID else {
                        return
                    }
                    try self.deleteRecord(id: fileId)
                }catch {
                    fatalError("Record deletion failed:\(error.localizedDescription)")
                }
            }
            .contextMenu(forSelectionType: DetectedFile.ID.self) { ids in
                if let id = ids.first {
                    Button("Delete entry", role: .destructive){
                        do {
                            try self.deleteRecord(id: id)
                        }catch {
                            fatalError("Record deletion failed:\(error.localizedDescription)")
                        }
                    }
                }
                
            }
            
        }
    }
    private func deleteRecord(id: DetectedFile.ID) throws {
        guard let entry = self.files.first(where: { $0.id == id }) else {
            return
        }
        if self.selectedFileID == id {
            self.selectedFileID = nil
        }
        try entry.delete(ctx: self.modelContext)
    }
}

#Preview {
    DetectedFilesView()
}
