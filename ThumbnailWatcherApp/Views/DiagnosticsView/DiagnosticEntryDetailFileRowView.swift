//
//  DiagnosticEntryDetailFileRowView.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 25/12/2026.
//

import SwiftUI

struct DiagnosticEntryDetailFileRowView: View {
    let path:String
    let url:URL
    let exists:Bool
    let filename: String
    
    
    init(path:String){
        self.path = path
        self.url = URL(fileURLWithPath: path)
        self.exists = FileManager.default.fileExists(atPath: path)
        self.filename = self.url.lastPathComponent
    }
    
    
    var body: some View {
        HStack{
            Image(nsImage: NSWorkspace.shared.icon(forFile: self.path))
                .resizable()
                .frame(width: 20, height: 20)
            
            Text(self.filename)
                .lineLimit(1)
                .truncationMode(.middle)
            
            if !exists {
                Text("Unavailable")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if exists {
                Button {
                    // Open in Finder
                    NSWorkspace.shared.activateFileViewerSelecting([self.url])
                } label: {
                    Label("Open in Finder", systemImage: "magnifyingglass")
                        .buttonStyle(.borderless)
                }
                .help(path)
            }
            
        }
    }
}

#Preview {
    DiagnosticEntryDetailFileRowView(path: "/dev/null")
}
