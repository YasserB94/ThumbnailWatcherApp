//
//  ThumbnailWatcherApp.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import SwiftUI
import ThumbnailWatch

@main
struct ThumbnailWatcherApp: App {
    @State private var vm:WatcherViewModel
    @State private var settings:AppSettings
    private let watcher: ThumbnailWatcher
    
    
    init() {
        let settings = AppSettings()
        self._settings = State(initialValue: settings)
        
        do {
            let watcher = try ThumbnailWatcher(
                onTerminated: { terminatedProcesses in
                    print("Terminated \(terminatedProcesses.count) processes:")
                    for p in terminatedProcesses {
                        print(" \(p.info.name)")
                    }
                },
                onBeforeTerminationCallback: { process, filePaths in
                    print("About to terminate process: \(process.name)")
                    print(" Open files: ")
                    for f in filePaths {
                        print("    \(f)")
                    }
                },
                // TODO: Setting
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
        }.defaultSize(width:800,height:800)
        
        
    }
}
