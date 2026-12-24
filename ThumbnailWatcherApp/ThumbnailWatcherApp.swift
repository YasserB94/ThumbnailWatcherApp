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
    
    private let diagnostics:ModelContainer
    
    
    init() {
        let settings = AppSettings()
        self._settings = State(initialValue: settings)
        
        do {
            let diagnostics = try ModelContainer(for: DiagnosticEntry.self)
            self.diagnostics = diagnostics
            let watcher = try ThumbnailWatcher(
                onTerminated: { _ ,terminatedProcesses in
                    print("Terminated \(terminatedProcesses.count) processes:")
                    
                    for p in terminatedProcesses {
                        print(" \(p.info.name)")
                    }
                },
                onBeforeTerminationCallback: { incidentID , process, filePaths in
                    let ctx = ModelContext(diagnostics)
                    let entry = DiagnosticEntry(incidentID: incidentID, process: process, filePaths: filePaths)
                    ctx.insert(entry)
                    try ctx.save()
                },
                terminationThreshold: settings.terminationThreshold,
                interval: .seconds(settings.monitoringInterval),
                processNames: ["bat"]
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
        
        Window("Diagnostics", id: "diagnostics") {
            DiagnosticsView()
        }
        .modelContainer(self.diagnostics)
        .defaultSize(width:800,height:800)
        
        
    }
}
