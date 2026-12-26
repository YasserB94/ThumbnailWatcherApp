//
//  ThumbnailWatcherApp.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import SwiftUI
import ThumbnailWatch
import SwiftData

@main
struct ThumbnailWatcherApp: App {
    @State private var vm:WatcherViewModel
    @State private var settings:AppSettings
    private let watcher: ThumbnailWatcher
    
    private let modelContainer:ModelContainer
    
    
    init() {
        let settings = AppSettings()
        self._settings = State(initialValue: settings)
        
        do {
            let modelContainer = try ModelContainer(for: DiagnosticEntry.self, DetectedFile.self)
            self.modelContainer = modelContainer
            let watcher = try ThumbnailWatcher(
                onTerminated: { _ ,terminatedProcesses in
                    print("Terminated \(terminatedProcesses.count) processes:")
                    
                    for p in terminatedProcesses {
                        print(" \(p.info.name)")
                    }
                },
                onBeforeTerminationCallback: { incidentID , process, filePaths in
                    // Store incident entry
                    let ctx = ModelContext(modelContainer)
                    let entry = DiagnosticEntry(incidentID: incidentID, process: process, filePaths: filePaths)
                    ctx.insert(entry)
                   
  
                    // Store associated unique actual files
                    for path in Set(entry.visibleFilePaths) {
                        let file = try DetectedFile.firstOrInsert(path: path, context: ctx)
                        // Associate to DiagnosticEntry
                        entry.detectedFiles.append(file)
                    }
                    
                   // Persist
                    try ctx.save()
                },
                terminationThreshold: settings.terminationThreshold,
                interval: .seconds(settings.monitoringInterval),
                /// WARN: bat buffered and closed the file so the file was not detected on close.
                processNames: ["gtail"]
            )
            self.watcher = watcher
            let vm = WatcherViewModel(watcher: watcher)
            self._vm = State(initialValue: vm);
        }catch {
            fatalError("App Boot Failed \(error.localizedDescription)")
        }
        
        if self.settings.monitoringOnLaunch {
            self.vm.start()
        }
    }
    
    var body: some Scene {
        MenuBarExtra("ThumbnailWatcher", systemImage: "lamp.desk"){
            MenubarView(vm:self.vm)
        }
        .menuBarExtraStyle(.window)
        .onChange(of: self.settings.monitoringInterval) {
            Task {
                do{
                    try await  self.watcher.setInterval(.seconds(self.settings.monitoringInterval))
                }catch{
                    fatalError("Failed to update watcher interval: \(error.localizedDescription)")
                }
            }
        }
        .onChange(of: self.settings.terminationThreshold){
            Task{
                do{
                    try await self.watcher.setTerminationThreshold(self.settings.terminationThreshold)
                }catch{
                    fatalError("Failed to update watcher termination threshold: \(error.localizedDescription)")
                }
            }
        }
        
        Settings{
            SettingsView( settings: self.settings)
        }
        .modelContainer(self.modelContainer)
        
        Window("Diagnostics", id: "diagnostics") {
            DiagnosticsView()
        }
        .modelContainer(self.modelContainer)
        .defaultSize(width:800,height:800)
        
        
    }
}
